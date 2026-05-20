# watsonx.data — Lakehouse Provisioning & Operations

Everything below assumes you've already run `source ./scripts/ibm-env.sh login`
(or the equivalent `ibmcloud login`) and have the env from `auth/auth.md`.

watsonx.data = **Iceberg on COS** + **Presto (Java + C++)** + **Spark** +
**Milvus**, all governed through the **Metadata Service (MDS)** which speaks
the Iceberg REST + Unity Catalog APIs.

For the **canonical REST reference** (auth headers, endpoint paths,
request body schemas verified against the official OpenAPI spec), see
[`../v3-api/v3-api.md`](../v3-api/v3-api.md). The recipes below use
`cpdctl wx-data` (the friendlier surface), but each command maps 1:1 to a
v3 REST endpoint — use curl directly when cpdctl's stricter client-side
validation gets in the way (notably catalog_tags, no-colons-allowed).

## 1. Provision the watsonx.data instance

### 1a. Lite (free, 500 RU / 30 days — great for dev)

```bash
# Plan name is "lakehouse-lite" (NOT just "lite" — verified against the broker).
# Both `datacenter` and `use_case` are required; `use_case` must be "ai"
# (NOT "generative_ai" — release-note prose is misleading on this).
ibmcloud resource service-instance-create "$WXD_INSTANCE_NAME" \
  lakehouse lakehouse-lite "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP" \
  -p '{"datacenter":"ibm:us-south:dal","use_case":"ai"}'

# Other datacenter values: ibm:eu-de:fra, ibm:jp-tok:tok, aws:us-west-2.
# Datacenter must match the region you target.

# Capture GUID and CRN — cpdctl needs the CRN on SaaS, GUID on Software.
export WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance \
  "$WXD_INSTANCE_NAME" --output json | jq -r '.[0].guid')
export WX_DATA_INSTANCE_CRN=$(ibmcloud resource service-instance \
  "$WXD_INSTANCE_NAME" --output json | jq -r '.[0].crn')

# Provisioning is async; poll until state=active (typical ~80s).
for i in $(seq 1 30); do
  s=$(ibmcloud resource service-instance "$WXD_INSTANCE_NAME" \
        --output json | jq -r '.[0].state')
  echo "  state=$s"; [[ "$s" == active ]] && break; sleep 10
done
```

Lite plan auto-provisions a Presto (Java) engine, a small Spark engine, and
a starter Milvus service — you don't need to create them separately. A
read-only sample catalog `sample_data` (GoSales) is attached for tinkering.

### 1b. Enterprise (production, account-scoped metadata)

```bash
ibmcloud resource service-instance-create "$WXD_INSTANCE_NAME" \
  lakehouse-enterprise "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP" \
  -p '{"vpe_required":"true"}'           # private endpoint
```

### 1c. Terraform (recommended for prod)

IBM ships an official module — `terraform-ibm-modules/watsonx-data/ibm`.
See `recipes.md` for the snippet; prefer this over imperative provisioning
for anything you'll keep more than a week.

## 2. Storage: COS instance + bucket per catalog

### 2a. COS instance (one per environment, not per catalog)

```bash
ibmcloud resource service-instance-create "$COS_INSTANCE_NAME" \
  cloud-object-storage standard global \
  -g "$IBM_RESOURCE_GROUP"

export COS_INSTANCE_CRN=$(ibmcloud resource service-instance \
  "$COS_INSTANCE_NAME" --output json | jq -r '.[0].crn')

ibmcloud cos config crn --crn "$COS_INSTANCE_CRN" --force
ibmcloud cos config region --region "$IBM_REGION"
```

### 2b. Bucket per catalog (one bucket = one catalog)

```bash
ibmcloud cos bucket-create \
  --bucket  wxd-prod-finance \
  --class   smart \
  --ibm-service-instance-id "$COS_INSTANCE_CRN" \
  --region  "$IBM_REGION"
```

### 2c. HMAC credentials (watsonx.data registers the bucket with HMAC keys)

```bash
ibmcloud resource service-key-create cos-hmac Writer \
  --instance-name "$COS_INSTANCE_NAME" \
  --parameters '{"HMAC":true}'

export COS_HMAC_AK=$(ibmcloud resource service-key cos-hmac --output json \
  | jq -r '.[0].credentials.cos_hmac_keys.access_key_id')
export COS_HMAC_SK=$(ibmcloud resource service-key cos-hmac --output json \
  | jq -r '.[0].credentials.cos_hmac_keys.secret_access_key')
```

## 3. Register the bucket as a catalog in watsonx.data

The command is `cpdctl wx-data bucket create` (renamed from `register` in
cpdctl 1.8.x). Critical gotchas for the JSON shape, verified the hard way:

- For `ibm_cos`, **omit** `auth_mode` and `provider` — the API rejects them
  with `"AuthMode must be empty for this type of connector"` and
  `"Provider must be empty for this type of connector"`. Those fields are
  only valid for ADLS (`auth_mode`) and generic S3 (`provider`).
- Catalog `catalog_tags` must match `^[A-Za-z0-9 _-]+$` — **no colons**.
  Use `env-dev` not `env:dev`.
- `--instance-id` takes the **CRN** on SaaS, **GUID** on CP4D Software.

```bash
cpdctl wx-data bucket create \
  --instance-id    "$WX_DATA_INSTANCE_CRN" \
  --type           ibm_cos \
  --display-name   "wxd-prod-finance" \
  --description    "Iceberg lakehouse — finance domain" \
  --managed-by     customer \
  --region         "$IBM_REGION" \
  --associated-catalog '{
    "catalog_name": "iceberg_finance",
    "catalog_type": "iceberg",
    "catalog_tags": ["env-prod","domain-finance"]
  }' \
  --connection "$(jq -n --arg ak "$COS_HMAC_AK" --arg sk "$COS_HMAC_SK" \
     --arg region "$IBM_REGION" --arg bucket "$BUCKET" '{
        name:        $bucket,
        endpoint:    ("https://s3." + $region + ".cloud-object-storage.appdomain.cloud"),
        region:      $region,
        access_key:  $ak,
        secret_key:  $sk
     }')"
```

Using `jq -n` for the connection JSON keeps the secrets out of your shell
history and the chat transcript. **Never inline HMAC values into a here-doc
that gets logged.** See `auth/auth.md` §8 for vault patterns.

Other supported `--type` values (full v3 enum): `aws_s3`, `s3`, `minio`,
`ibm_cos`, `ibm_ceph`, `adls_gen1`, `adls_gen2`, `google_cs`, `ozone`,
`ibm_storage_scale`.

Other supported `catalog_type` values: `hive`, `iceberg`, `delta`, `hudi`.

**Naming alias**: what `cpdctl` calls a "bucket" is what v3 REST calls a
**`storage_registration`**. Same object, two names. See
[`../v3-api/v3-api.md`](../v3-api/v3-api.md) for the direct-curl equivalent
of every `cpdctl wx-data bucket` command.

## 4. Engines

watsonx.data bills per engine. **Isolate** to make AI cost observable.

### 4a. Presto (Java) — governed SQL, BI, IKC integration, broad connectors

```bash
cpdctl wx-data engine create \
  --engine-display-name "presto_bi" \
  --engine-type         presto \
  --engine-version      0.294 \
  --engine-size         small
```

### 4b. Presto (C++) — high-throughput, Query Optimizer eligible

```bash
cpdctl wx-data engine create \
  --engine-display-name "presto_fast" \
  --engine-type         prestissimo \
  --engine-version      0.294 \
  --engine-size         medium
```

### 4c. Spark — ingestion, Iceberg maintenance, MoR↔CoW, dbt-spark

```bash
cpdctl wx-data engine create \
  --engine-display-name "spark_etl" \
  --engine-type         spark \
  --engine-version      3.5 \
  --engine-size         small
```

### 4d. Milvus — vector store for RAG (used by watsonx.ai)

```bash
cpdctl wx-data service create \
  --service-display-name "milvus_rag" \
  --service-type         milvus \
  --service-size         small
```

### 4e. Associate catalogs to engines

```bash
cpdctl wx-data catalog associate \
  --catalog-name iceberg_finance --engine-name presto_bi
cpdctl wx-data catalog associate \
  --catalog-name iceberg_finance --engine-name spark_etl
```

## 5. Query: Presto CLI from your laptop

Get connection info:

```bash
cpdctl wx-data service get-connection-info \
  --engine-name presto_bi --output json
```

Then run SQL with `presto-cli` (or `dbeaver`/`dbt`):

```bash
presto --server "$(jq -r .external_host conn.json):443" \
       --catalog iceberg_finance --schema public \
       --user "ibmlhapikey_$IBM_ACCOUNT_ID" --password
# password = your IBM_API_KEY
```

### Typical first SQL

```sql
CREATE SCHEMA IF NOT EXISTS iceberg_finance.raw;

CREATE TABLE iceberg_finance.raw.payments (
  payment_id   BIGINT,
  customer_id  BIGINT,
  amount       DECIMAL(12,2),
  paid_at      TIMESTAMP,
  source       VARCHAR(32)
)
WITH (format = 'PARQUET', partitioning = ARRAY['day(paid_at)']);

-- Time-travel & branches (Iceberg)
SELECT * FROM iceberg_finance.raw.payments
  FOR VERSION AS OF 'eod-2026-05-17';

-- Sorted writes for BI performance
ALTER TABLE iceberg_finance.raw.payments
  SET PROPERTIES sorted_by = ARRAY['paid_at'];
```

## 6. Ingestion

### 6a. Lightweight (< 2 MB) — built-in Lite ingestion

```bash
cpdctl wx-data ingestion create \
  --engine-name           spark_etl \
  --source-file           s3a://wxd-stage/payments_2026-05-17.csv \
  --target-catalog        iceberg_finance \
  --target-schema         raw \
  --target-table          payments \
  --file-format           csv \
  --create-table-if-not-exists true
```

### 6b. Larger / scheduled — Spark application

```bash
cpdctl wx-data sparkjob create \
  --engine-name      spark_etl \
  --application     "s3a://wxd-stage/jobs/load_payments.py" \
  --arguments '["--date","2026-05-17","--target","iceberg_finance.raw.payments"]' \
  --conf '{"spark.hadoop.wxd.apiKey":"Basic <base64 of ibmlhapikey_'$IBM_ACCOUNT_ID':'$IBM_API_KEY'>"}'
```

See `recipes.md` → "End-to-end ingest" for the matching PySpark code.

### 6c. Maintenance (compaction, snapshot expire, manifest rewrite)

```bash
cpdctl wx-data tablemaint create \
  --engine-name     spark_etl \
  --catalog         iceberg_finance \
  --schema          raw \
  --table           payments \
  --operation       rewrite_data_files
```

Supported operations: `rewrite_data_files`, `rewrite_manifests`,
`expire_snapshots`, `remove_orphan_files`.

## 7. Access management inside watsonx.data

```bash
# Grant a user/group rights on a catalog
cpdctl wx-data access-control update \
  --resource-type catalog --resource-name iceberg_finance \
  --principal-type user --principal-id finance-bi@example.com \
  --role User

# Roles available: Admin · User · Viewer · Manager (NF1+)
```

For column-masking / row-filtering you wire IKC into watsonx.data — see
`knowledge-catalog/knowledge-catalog.md` → "Enforcement in watsonx.data".

## 8. MCP server (agent integration, 2.3.1+)

watsonx.data ships a **remote MCP server** so Claude / OpenAI agents can hit
the lakehouse with natural language while respecting IKC policies. Enable it:

```bash
cpdctl wx-data service create \
  --service-display-name "mcp_lakehouse" \
  --service-type         mcp_server
```

The skill `bowser` can validate the console URL the command returns.

## 9. Cost & observability

- One **warehouse-equivalent per engine** — separate `presto_bi`,
  `presto_fast`, `spark_etl`, `spark_ai` so the bill itemizes.
- Turn on **OpenTelemetry** (2.3+): metrics from Presto Java/C++/Gluten and
  Spark go to Instana / Grafana / Prometheus.
- Use **Query History Monitoring & Management (QHMM)** for per-query
  CPU/memory in the Query history UI.

## 10. Common errors

| Error | Cause / fix |
|---|---|
| `[SCHEMA_NOT_FOUND]` from Spark | Catalog not associated with the engine. Run `cpdctl wx-data catalog associate`. |
| `403 forbidden` on Presto query | User is not assigned a data policy in IKC, or no `Editor` on the catalog. |
| `Bucket already exists in another account` | COS bucket names are global — prefix with your account, e.g. `wxd-prod-finance-$IBM_ACCOUNT_ID`. |
| `Iceberg writes failing intermittently` | Pre-2.3.1 split commit; upgrade or set `iceberg.engine.hive.lock-enabled=true` at the catalog level. |
| `ibmlhapikey username deprecated` | Use `ibmlhapikey_<account_id>` (2.3 removed the legacy form). |

## 11. Where next

- Governance & lineage end-to-end → `knowledge-catalog/knowledge-catalog.md`
- RAG over Iceberg + Milvus → `watsonx-ai/watsonx-ai.md`
- DataStage / Watson Query / Match 360 → `datastage-dv/datastage-dv.md`
- Greenfield one-script setup → `recipes.md`
