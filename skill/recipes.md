# End-to-end Recipes

Copy-paste recipes that string the sub-docs together. All assume:

```bash
source ./scripts/ibm-env.sh login        # exports IBM_API_KEY + ibmcloud login
export IBM_RESOURCE_GROUP=Default
```

---

## R1. Greenfield data fabric in one script

Provisions: COS · watsonx.data Lite · Iceberg catalog · Presto + Spark
engines · Milvus · IKC project + catalog · watsonx.ai · deployment space.

```bash
#!/usr/bin/env bash
set -euo pipefail
source ./scripts/ibm-env.sh

ENV="dev"; DOMAIN="finance"
COS=cos-$ENV
WXD=wxd-$ENV
WXAI=wxai-$ENV
BUCKET=wxd-$ENV-$DOMAIN-$IBM_ACCOUNT_ID    # buckets are globally unique
CATALOG=iceberg_$DOMAIN

# --- 1. COS + bucket + HMAC key ----------------------------------------------
ibmcloud resource service-instance-create $COS cloud-object-storage \
  standard global -g "$IBM_RESOURCE_GROUP" || true
COS_CRN=$(ibmcloud resource service-instance $COS --output json | jq -r '.[0].crn')
ibmcloud cos config crn --crn "$COS_CRN" --force
ibmcloud cos bucket-create --bucket $BUCKET --class smart \
  --ibm-service-instance-id "$COS_CRN" --region "$IBM_REGION" || true

ibmcloud resource service-key-create cos-hmac Writer \
  --instance-name $COS --parameters '{"HMAC":true}' || true
AK=$(ibmcloud resource service-key cos-hmac --output json \
  | jq -r '.[0].credentials.cos_hmac_keys.access_key_id')
SK=$(ibmcloud resource service-key cos-hmac --output json \
  | jq -r '.[0].credentials.cos_hmac_keys.secret_access_key')

# --- 2. watsonx.data instance ------------------------------------------------
ibmcloud resource service-instance-create $WXD lakehouse lite "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP" -p '{"use_case":"generative_ai"}' || true
WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance $WXD --output json \
  | jq -r '.[0].guid')
cpdctl config profile set wx --ibmcloud
cpdctl config profile use wx
cpdctl config profile set wx --wx-data-instance-id "$WX_DATA_INSTANCE_ID"

# --- 3. Register bucket as Iceberg catalog -----------------------------------
cpdctl wx-data bucket register \
  --bucket-name $BUCKET --bucket-type ibm_cos \
  --endpoint "s3.${IBM_REGION}.cloud-object-storage.appdomain.cloud" \
  --access-key "$AK" --secret-key "$SK" \
  --catalog-name $CATALOG --catalog-type iceberg

# --- 4. Engines --------------------------------------------------------------
cpdctl wx-data engine create --engine-display-name presto_bi  \
  --engine-type presto --engine-version 0.294 --engine-size small
cpdctl wx-data engine create --engine-display-name spark_etl \
  --engine-type spark  --engine-version 3.5   --engine-size small
cpdctl wx-data service create --service-display-name milvus_rag \
  --service-type milvus --service-size small

for E in presto_bi spark_etl; do
  cpdctl wx-data catalog associate --catalog-name $CATALOG --engine-name $E
done

# --- 5. watsonx.ai instance + IKC project + space ---------------------------
ibmcloud resource service-instance-create $WXAI pm-20 v2-standard "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP" || true
WX_AI_INSTANCE_CRN=$(ibmcloud resource service-instance $WXAI --output json \
  | jq -r '.[0].crn')

PROJECT_ID=$(cpdctl project create --name fabric-$ENV \
  --storage '{"type":"assetfiles","guid":"'"$(uuidgen)"'"}' \
  --output json -j metadata.guid --raw-output)

SPACE_ID=$(cpdctl space create --name fabric-$ENV-space \
  --output json -j metadata.id --raw-output)

IAM_TOKEN=$(ibmcloud iam oauth-tokens --output json | jq -r .iam_token)
curl -s -X PATCH "https://api.dataplatform.cloud.ibm.com/v2/spaces/$SPACE_ID" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '[{"op":"add","path":"/compute","value":[{
    "name":"'$WXAI'","crn":"'"$WX_AI_INSTANCE_CRN"'"}]}]' > /dev/null

cat <<EOF
✓ Data fabric ready for env=$ENV
  WX_DATA_INSTANCE_ID=$WX_DATA_INSTANCE_ID
  COS_CRN=$COS_CRN
  CATALOG=$CATALOG  BUCKET=$BUCKET
  PROJECT_ID=$PROJECT_ID  SPACE_ID=$SPACE_ID
EOF
```

Save as `scripts/fabric-up.sh`. Idempotent (the `|| true` guards) — safe
to re-run.

---

## R2. Ingest CSV → Iceberg via Spark, with column masking

`scripts/load_payments.py` (submitted via `cpdctl wx-data sparkjob create`):

```python
from pyspark.sql import SparkSession
spark = (SparkSession.builder
         .appName("load_payments")
         .enableHiveSupport().getOrCreate())

src = spark.read.option("header","true").csv("s3a://wxd-stage/payments_2026-05-17.csv")

(src.writeTo("iceberg_finance.raw.payments")
    .using("iceberg")
    .tableProperty("format-version","2")
    .partitionedBy("days(paid_at)")
    .createOrReplace())
```

Submit:

```bash
cpdctl wx-data sparkjob create \
  --engine-name spark_etl \
  --application "s3a://wxd-stage/jobs/load_payments.py" \
  --conf '{
    "spark.hadoop.wxd.apiKey":"Basic '$(echo -n "ibmlhapikey_$IBM_ACCOUNT_ID:$IBM_API_KEY" | base64)'"
  }'
```

Add IKC masking *after* the table exists:

```bash
# 1. Tag column with classification "Email"
curl -X POST "https://api.dataplatform.cloud.ibm.com/v2/assets/<asset_id>/assignments" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{"column_classifications":[{"column":"customer_email","name":"Email"}]}'

# 2. Rule (see knowledge-catalog/knowledge-catalog.md §6) → REDACT
```

Query as a non-privileged user — `customer_email` returns `***`.

---

## R3. RAG on Iceberg + Milvus + Granite

End-to-end, three steps:

```python
# (1) embed governed Iceberg rows into Milvus
from pyspark.sql import SparkSession
from ibm_watsonx_ai.foundation_models import Embeddings
from ibm_watsonx_ai import Credentials
from pymilvus import connections, Collection, FieldSchema, CollectionSchema, DataType

spark = SparkSession.builder.appName("kb-embed").enableHiveSupport().getOrCreate()
df = spark.sql("SELECT policy_id, policy_text FROM iceberg_finance.mart.policies")

creds = Credentials(url=f"https://{IBM_REGION}.ml.cloud.ibm.com", api_key=IBM_API_KEY)
emb = Embeddings(model_id="ibm/slate-125m-english-rtrvr",
                 credentials=creds, project_id=PROJECT_ID)

rows = df.collect()
vecs = emb.embed_documents([r.policy_text for r in rows])

connections.connect(uri=MILVUS_URI,
                    token=f"ibmlhapikey_{IBM_ACCOUNT_ID}:{IBM_API_KEY}")
col = Collection("policy_kb")
col.insert([[r.policy_id for r in rows], vecs, [r.policy_text for r in rows]])
col.load()
```

```python
# (2) retrieve + generate behind a deployed prompt template
from ibm_watsonx_ai.foundation_models import ModelInference
def answer(q):
    qv = emb.embed_query(q)
    hits = col.search(data=[qv], anns_field="vector",
                      param={"metric_type":"COSINE"}, limit=5)
    ctx = "\n---\n".join(h.entity.get("policy_text") for h in hits[0])
    mdl = ModelInference(model_id="ibm/granite-3-8b-instruct",
                         credentials=creds, project_id=PROJECT_ID)
    return mdl.generate_text(
        prompt=f"Use only the context.\n\n{ctx}\n\nQuestion: {q}\nAnswer:",
        params={"decoding_method":"greedy","max_new_tokens":250},
        moderations={"hap":{"input":{"enabled":True},
                            "output":{"enabled":True}},
                     "pii":{"output":{"enabled":True,
                                       "mask":{"remove_entity_value":True}}}})
```

```bash
# (3) ship it as a Code Engine app (workload-identity, no static key)
ibmcloud ce project create --name fabric-runtime
ibmcloud ce app create --name policy-qa \
  --image icr.io/<ns>/policy-qa:1.0.0 \
  --env IBM_REGION="$IBM_REGION" \
  --env PROJECT_ID="$PROJECT_ID" \
  --env MILVUS_URI="$MILVUS_URI" \
  --trusted-profile tp-codeengine
```

Lineage in IKC now shows: `policies (Iceberg) → policy_kb (Milvus) →
policy-qa deployment → Granite model`, with factsheets logging every call.

---

## R4. dbt-on-Presto for governed transforms

`profiles.yml`:

```yaml
wxd:
  target: prod
  outputs:
    prod:
      type: presto
      method: ldap
      user: ibmlhapikey_<IBM_ACCOUNT_ID>
      password: "{{ env_var('IBM_API_KEY') }}"
      host: <presto_external_host>
      port: 443
      database: iceberg_finance
      schema: mart
      threads: 8
      http_scheme: https
```

Install + run:

```bash
pip install dbt-watsonx-presto
dbt deps && dbt build --target prod
```

Every model lands as an Iceberg table; IKC auto-discovers it because the
Presto connection was registered in IKC.

---

## R5. Terraform reference

`main.tf`:

```hcl
terraform {
  required_providers {
    ibm = { source = "IBM-Cloud/ibm", version = ">= 1.65.0" }
  }
}

provider "ibm" {
  ibmcloud_api_key = var.ibm_api_key
  region           = var.region
}

module "watsonx_data" {
  source  = "terraform-ibm-modules/watsonx-data/ibm"
  version = ">= 1.0.0"

  resource_group_id = data.ibm_resource_group.rg.id
  region            = var.region
  plan              = "lakehouse-enterprise"
  instance_name     = "wxd-prod"
  vpe_required      = true
}

module "watsonx_ai" {
  source  = "terraform-ibm-modules/watsonx-ai/ibm"
  version = ">= 0.4.0"

  resource_group_id = data.ibm_resource_group.rg.id
  region            = var.region
  plan              = "v2-standard"
  instance_name     = "wxai-prod"
}

resource "ibm_iam_service_id" "ci" { name = "sid-datafabric-ci" }
resource "ibm_iam_access_group" "admin" { name = "ag-datafabric-admin" }
resource "ibm_iam_access_group_members" "ci" {
  access_group_id = ibm_iam_access_group.admin.id
  iam_service_ids = [ibm_iam_service_id.ci.id]
}
```

`terraform apply` and you have the same instances as R1, declaratively.

---

## R6. Smoke test — every layer answers

```bash
ibmcloud resource service-instances --service-name lakehouse | grep wxd
ibmcloud resource service-instances --service-name pm-20     | grep wxai
ibmcloud cos buckets                                       | grep wxd-
cpdctl project list  --output json -j 'resources[].entity.name'
cpdctl space list    --output json -j 'resources[].entity.name'
cpdctl wx-data engine  list
cpdctl wx-data catalog list
cpdctl wx-ai  deployment list --space-id "$SPACE_ID"
```

If all six commands return non-empty results, your data fabric is wired
end-to-end.

---

## R7. Tear down (dev only — never in prod!)

```bash
cpdctl wx-data engine  list --output json -j 'resources[].id'  | xargs -n1 cpdctl wx-data engine delete --engine-id
cpdctl wx-data service list --output json -j 'resources[].id'  | xargs -n1 cpdctl wx-data service delete --service-id
ibmcloud resource service-instance-delete "$WXD_INSTANCE_NAME"  -f --recursive
ibmcloud resource service-instance-delete "$WXAI_INSTANCE_NAME" -f --recursive
ibmcloud cos bucket-delete --bucket $BUCKET --force
ibmcloud resource service-instance-delete "$COS_INSTANCE_NAME" -f --recursive
```
