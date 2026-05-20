# IBM Knowledge Catalog (IKC) — Governance, Lineage, Masking

IKC is the **governance plane** of the data fabric. Nothing else in the
stack (watsonx.data, DataStage, watsonx.ai) gets policy enforcement or
lineage unless the connection and asset are first registered here.

Mental model:

```
Connection → Asset → Term/Category (glossary)
                   ↘ Classification (PII, PHI, …)
                   ↘ Data-protection rule (mask, deny, row-filter)
                   ↘ Enforced by Common Policy Gateway (CPG) in watsonx.data, DataStage, …
```

## 1. Provision IKC

IKC is part of the **watsonx.governance** / Cloud Pak for Data service plan.

```bash
# As-a-Service plan name varies by region; check the catalog
ibmcloud catalog search "Knowledge Catalog"

ibmcloud resource service-instance-create ikc-prod \
  data-science-experience professional-v1 "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP"

# Default Watson Studio + IKC come together. Capture GUID.
export IKC_INSTANCE_ID=$(ibmcloud resource service-instance ikc-prod \
  --output json | jq -r '.[0].guid')
```

## 2. Catalogs vs Projects vs Spaces

| Object | Purpose | CLI |
|---|---|---|
| **Catalog** | Governed, shared, asset-level ACL. Glossary lives here. | `cpdctl catalog ...` (where supported) + REST |
| **Project** | Team workbench: notebooks, jobs, flows, models. | `cpdctl project ...` |
| **Space** | Deployment target for ML/AI assets. | `cpdctl space ...` |

```bash
# Create the platform catalog (one per environment is typical)
curl -X POST "https://api.dataplatform.cloud.ibm.com/v2/catalogs" \
  -H "Authorization: Bearer $(ibmcloud iam oauth-tokens --output json | jq -r .iam_token)" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "fabric-prod",
    "description": "Production data fabric catalog",
    "generator": "cli",
    "bss_account_id": "'"$IBM_ACCOUNT_ID"'",
    "is_governed": true
  }'
export CATALOG_ID=<copy id from response>

# Analytics project
cpdctl project create --name fin-analytics \
  --storage '{"type":"assetfiles","guid":"'"$(uuidgen)"'"}' \
  --output json -j metadata.guid --raw-output | tee /tmp/proj.id
export PROJECT_ID=$(cat /tmp/proj.id)

# Deployment space (for watsonx.ai)
cpdctl space create --name fabric-prod-space \
  --output json -j metadata.id --raw-output | tee /tmp/space.id
export SPACE_ID=$(cat /tmp/space.id)
```

## 3. Connections (the registration step that makes lineage work)

Register **every** source/sink as an IKC connection before pointing
watsonx.data or DataStage at it. The connection ID is what links lineage
events across services.

```bash
# Example: connect to a watsonx.data Presto engine (so IKC can govern queries)
cpdctl connection create \
  --project-id "$PROJECT_ID" \
  --name conn-presto-bi \
  --datasource-type-name presto \
  --properties '{
    "host":"<presto_external_host>",
    "port":"443",
    "ssl":"true",
    "username":"ibmlhapikey_'"$IBM_ACCOUNT_ID"'",
    "password":"'"$IBM_API_KEY"'"
  }'
```

Other datasource type names you'll use a lot: `db2`, `netezza`, `snowflake`,
`postgres`, `sqlserver`, `oracle`, `s3` (generic S3 / COS), `kafka`,
`teradata`, `mongodb`, `salesforce`, `databricks`.

## 4. Data assets (the governable unit)

A *data asset* is a row in IKC pointing at a (file | table | view | API)
that you want the fabric to know about.

### 4a. Connected data asset (recommended — no copy)

```bash
ASSET_METADATA='{
  "name":"payments",
  "asset_type":"data_asset",
  "origin_country":"us",
  "asset_category":"USER"
}'

ASSET_ENTITY='{
  "data_asset":{ "mime_type":"application/x-iceberg", "dataset": true }
}'

ATTACHMENTS='[
  {
    "asset_type":"data_asset",
    "connection_id":"<conn_id_from_step_3>",
    "connection_path":"iceberg_finance/raw/payments"
  }
]'

cpdctl asset data-asset create \
  --project-id "$PROJECT_ID" \
  --metadata    "$ASSET_METADATA" \
  --entity      "$ASSET_ENTITY" \
  --attachments "$ATTACHMENTS" \
  --output json
```

### 4b. Uploaded file (for one-off CSVs)

```bash
cpdctl asset data-asset upload \
  --file ./payments_2026-05-17.csv \
  --project-id "$PROJECT_ID" \
  --mime "text/csv" \
  --tag "finance" --progress true
```

### 4c. Promote project asset → catalog (governed)

```bash
cpdctl asset publish \
  --asset-id "$ASSET_ID" --project-id "$PROJECT_ID" \
  --catalog-id "$CATALOG_ID"
```

## 5. Glossary: categories, terms, classifications

The glossary is what gives every column a business name and links it to
the governance rules.

```bash
# Categories (folders in the glossary tree)
curl -X POST "https://api.dataplatform.cloud.ibm.com/v3/categories" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{"name":"Finance","short_description":"Finance domain"}'

# Business terms
curl -X POST "https://api.dataplatform.cloud.ibm.com/v3/business_terms" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{"name":"Payment Amount","parent_category_id":"<cat_id>",
       "short_description":"Monetary value of a single payment"}'

# Classifications (system: PII, PHI; or custom)
curl -X POST "https://api.dataplatform.cloud.ibm.com/v3/classifications" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{"name":"Confidential - Finance","data_class":"sensitive"}'
```

Then assign terms/classifications to assets via
`POST /v2/assets/<asset_id>/assignments` — IKC will also **auto-classify**
columns when you enable profiling on the asset.

## 6. Governance rules (the policies)

```bash
# Data-protection rule: mask `customer_email` for anyone not in role Finance-PII
curl -X POST "https://api.dataplatform.cloud.ibm.com/v3/enforcement/rules" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{
    "name":"Mask email except Finance-PII",
    "rule_type":"data_protection",
    "action":"Transform",
    "transform":"REDACT",
    "criteria":{
      "asset_classification":["Confidential - Finance"],
      "column_classification":["Email"],
      "exclude_principals":[{"type":"role","value":"Finance-PII"}]
    }
  }'
```

Rule actions: `Deny`, `Transform` (`REDACT`, `OBFUSCATE`, `SUBSTITUTE`),
`Filter` (row-level).

## 7. Enforcement in watsonx.data

Wire IKC into the lakehouse so the rules above actually fire on every
Presto/Spark query:

```bash
# Configurations → Integrations → IBM Knowledge Catalog → Connect
cpdctl wx-data service create \
  --service-display-name ikc-cpg \
  --service-type         cpg \
  --properties '{"policy_engine":"ikc","instance_id":"'"$IKC_INSTANCE_ID"'"}'
```

From that point on:

- Presto Java + C++ both consult the **Common Policy Gateway (CPG)** before
  returning rows.
- Column masking and row-level filters defined in IKC are applied in-engine.
- Audit events flow into IBM Cloud Logs / Instana.

## 8. Lineage

Two flavors:

1. **Implicit**: any DataStage flow, Spark ingestion job submitted through
   `cpdctl wx-data sparkjob create`, or Presto query goes through CPG, which
   publishes events to the lineage graph automatically.
2. **External (Manta)**: integrate IBM Manta for column-level lineage across
   tools that don't natively emit OpenLineage:
   ```
   Configurations → Integrations → Manta Data Lineage → Connect
   ```

Browse via the IKC UI, or query:

```bash
curl "https://api.dataplatform.cloud.ibm.com/v3/lineage/assets/$ASSET_ID/upstream" \
  -H "Authorization: Bearer $IAM_TOKEN"
```

## 9. Semantic Automation for Data Enrichment (SAL)

SAL = generative AI inside IKC. It reads each profiled column, suggests
business terms, classifications, and descriptions. Provision it (Lite plan
gets a 30-day trial):

```
watsonx.data console → Configurations → Semantic automation → Register
```

Once registered, every new asset gets auto-tagging in minutes. This is the
"AI for the catalog" that pairs with watsonx.ai's "catalog for the AI".

## 10. Common patterns

| Want to … | Do this |
|---|---|
| Mask PII before BI users see it | Tag column `Email`/`Phone` → rule `Transform/REDACT` excluding role `BI-Sensitive`. |
| Allow data scientists raw access in projects only | Catalog has the masked rule; project membership for scientists adds an override role with `Allow`. |
| Push governance to Snowflake/Databricks | Use the **Common Policy Gateway connector** (downloadable plugin) — the same IKC rule fires there. |
| Track which model was trained on which masked data | watsonx.governance factsheet auto-captures the catalog asset ID + rule IDs at training time (see `watsonx-ai/watsonx-ai.md`). |

## 11. Where next

- Enforce + query → `watsonx-data/watsonx-data.md`
- Build a governed RAG pipeline → `watsonx-ai/watsonx-ai.md`
- ETL with lineage → `datastage-dv/datastage-dv.md`
