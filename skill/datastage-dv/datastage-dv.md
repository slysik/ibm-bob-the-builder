# DataStage, Data Virtualization / Watson Query, Match 360 / MDM

These three IBM services round out the **movement, federation, and master-data**
sides of the data fabric. They all sit on the same IKC catalog/project model
as watsonx.data and watsonx.ai, so connections + assets you registered in
`knowledge-catalog/knowledge-catalog.md` are reusable here.

---

## 1. DataStage (ETL / ELT)

### 1a. Provision

```bash
# As-a-Service plan
ibmcloud resource service-instance-create datastage-prod \
  data-stage standard "$IBM_REGION" -g "$IBM_RESOURCE_GROUP"

# Capture GUID for later API calls
export DATASTAGE_INSTANCE_ID=$(ibmcloud resource service-instance datastage-prod \
  --output json | jq -r '.[0].guid')
```

For Cloud Pak for Data Software, install the DataStage cartridge via
`cpd-cli manage apply-cr --components=datastage` instead.

### 1b. Create a flow (asset type `data_intg_flow`)

```bash
# Flow JSON typically authored in the canvas, exported, then versioned.
cpdctl datastage flow create \
  --project-id "$PROJECT_ID" \
  --name "payments_raw_to_iceberg" \
  --pipeline-flows @./flows/payments_raw_to_iceberg.json
```

The JSON references your IKC **connections** by ID — that's how lineage gets
emitted automatically. Sources/targets the platform supports natively:
S3 / COS / ADLS / GCS, Db2, Netezza, Oracle, SQL Server, PostgreSQL, MySQL,
MariaDB, Salesforce, SAP, Snowflake, Kafka, MongoDB, Teradata, watsonx.data
(via Presto connector), Databricks.

### 1c. Compile + run

```bash
cpdctl datastage flow compile  --project-id "$PROJECT_ID" --flow-id "$FLOW_ID"
cpdctl datastage flow run-create --project-id "$PROJECT_ID" --flow-id "$FLOW_ID" \
  --runtime-job-name "payments_raw_$(date +%F)"
```

### 1d. Scheduling

```bash
# Build a Job around the flow, then schedule the Job
cpdctl job create --project-id "$PROJECT_ID" \
  --asset-id "$FLOW_ID" --asset-type data_intg_flow \
  --name "payments_raw_nightly"

cpdctl job schedule create --project-id "$PROJECT_ID" --job-id "$JOB_ID" \
  --cron "0 2 * * *"
```

### 1e. Patterns

- Read from operational DB → IKC connection → DataStage Parallel
  transformer → COS staging bucket → watsonx.data Spark ingestion job
  writes Iceberg. *Avoid* writing directly into Iceberg from DataStage —
  let Spark handle Iceberg semantics.
- For CDC, prefer **DataStage CDC stages on top of IBM Data Replication**
  (the rebrand of CDC for IIDR).
- Encrypt at rest with the **DataStage masking stage** wired to the same
  IKC classifications you use in watsonx.data — single source of truth.

---

## 2. Data Virtualization / Watson Query (federated query)

Watson Query (the rebrand of Db2 Big SQL / Data Virtualization) lets you
query many heterogeneous sources as one SQL surface without copy.

### 2a. Provision

```bash
ibmcloud resource service-instance-create dv-prod \
  data-virtualization standard "$IBM_REGION" -g "$IBM_RESOURCE_GROUP"
```

### 2b. Register sources

Two ways, identical result:

1. **From the UI** — Watson Query → "Add data source" → pick the IKC
   connection you already registered. (Recommended: lineage flows
   automatically.)
2. **REST**:

```bash
curl -X POST "https://${DV_HOSTNAME}/icp4data-databases/dv/cpd/dvapiserver/v3/datasource_nodes" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{
    "dataSourceType":"PostgreSQL",
    "connectionDetails":{
      "node_name":"pg_finance",
      "hostname":"db.example.com","port":"5432",
      "database":"finance","username":"...","password":"..."
    }
  }'
```

### 2c. Virtualize tables

```bash
curl -X POST "https://${DV_HOSTNAME}/.../v2/virtualization/tables" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{
    "source_name":"pg_finance",
    "source_table_def":[
      {"schema":"public","table":"customers","virtual_schema":"FED",
       "virtual_table":"CUSTOMERS_PG"}
    ]
  }'
```

### 2d. Query — including from watsonx.data

A useful pattern: register the **Watson Query endpoint as a Db2 connector
inside watsonx.data**. Now Presto can join Iceberg facts against any
federated table:

```sql
SELECT p.amount, c.segment
FROM   iceberg_finance.raw.payments p
JOIN   db2_watsonquery.fed.customers_pg c USING (customer_id)
WHERE  p.paid_at >= DATE '2026-01-01';
```

---

## 3. Match 360 / Master Data Management

Match 360 on Cloud Pak for Data is the modern MDM offering: bring records
from many sources, link them with probabilistic matching, expose a master
entity view.

### 3a. Provision

```bash
ibmcloud resource service-instance-create match360-prod \
  master-data-connect standard "$IBM_REGION" -g "$IBM_RESOURCE_GROUP"
```

### 3b. Define a data model (Person, Organization, …)

Use the UI for the model designer; export the JSON when stable and version
it:

```bash
# Export the configured model
curl "https://api.dataplatform.cloud.ibm.com/mdm/v1/customers/<tenant>/data_model" \
  -H "Authorization: Bearer $IAM_TOKEN" > model.json
git add model.json && git commit -m "match360: bump person model v3"
```

### 3c. Load records

Three options:

| Option | When |
|---|---|
| Bulk CSV upload through the UI | One-off, < 10M records. |
| **DataStage flow → Match 360 connector** | Recurring, transformations needed. |
| Kafka topic + Match 360 streaming ingest | Real-time CDC. |

### 3d. Consume master entities downstream

Match 360 exposes a Postgres-compatible read endpoint. Register it as an
IKC connection, then federate via Watson Query, query from watsonx.data
Presto, or read into a Spark feature pipeline for watsonx.ai.

```sql
-- inside watsonx.data Presto, with match360 registered as a postgres catalog
SELECT m.master_id, m.full_name_canonical, p.lifetime_value
FROM   match360.public.persons m
JOIN   iceberg_finance.mart.customer_ltv p
       ON p.customer_id = m.source_keys['finance_db']::BIGINT;
```

---

## 4. Lineage across all three

Because every connection is registered in IKC, the lineage graph stitches:

```
operational DB ─▶ DataStage flow ─▶ COS bucket ─▶ watsonx.data Spark
                                                       │
                                                       ▼
                                                Iceberg table ─▶ Presto query ─▶ Prompt template ─▶ deployed FM
                                                       ▲
                                  Match 360 master ───┘
                                  Watson Query view ──┘
```

Validate by clicking through in IKC, or:

```bash
curl "https://api.dataplatform.cloud.ibm.com/v3/lineage/assets/$ASSET_ID/graph?direction=both&depth=4" \
  -H "Authorization: Bearer $IAM_TOKEN"
```

---

## 5. When to choose which mover

| Need | Pick |
|---|---|
| Heavy batch ETL with rich transforms, scheduled | **DataStage** |
| Query across sources without copying, ad-hoc | **Watson Query** |
| Build a 360-degree golden record | **Match 360** |
| Move small parquet/CSV into Iceberg | **watsonx.data Spark ingestion** (skip DataStage) |
| Sub-second CDC into the lakehouse | **IBM Data Replication → Kafka → Spark Structured Streaming** |

---

## 6. Where next

- Tie all of it into a one-script greenfield → `../recipes.md`
- Govern the connections and the resulting assets → `../knowledge-catalog/knowledge-catalog.md`
