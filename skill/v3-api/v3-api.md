# watsonx.data v3 REST API — Canonical Reference

This is the source-of-truth document for direct REST against watsonx.data
on IBM Cloud. Verified against the official OpenAPI spec
[`watsonxdata-v3.openapi.json`](watsonxdata-v3.openapi.json) (snapshot
date in `SNAPSHOT_DATE`).

## Why this exists

- The IBM **Python SDK** is still on `watsonx_data_v2` (last release
  0.8.0, July 2025 — predates the v3 GA in watsonx.data 2.2.1, Sept 2025).
- `cpdctl wx-data` wraps v3 but with **different naming** (e.g. "bucket"
  vs "storage_registration") and **stricter client-side validation**
  (e.g. catalog_tags regex). When `cpdctl` rejects something, the raw
  v3 API may still accept it.
- For Pi extensions, agents, and CI scripts that need a stable, well-typed
  interface, curl against v3 is the most reliable path.

## Endpoint base + auth

```text
https://${region}.lakehouse.cloud.ibm.com/lakehouse/api/v3
```

Regions: `us-south`, `us-east`, `eu-de`, `eu-gb`, `jp-tok`, `ca-tor`,
`au-syd`. The region in the URL must match where the watsonx.data instance
was provisioned.

**Every** v3 request needs **both** headers:

```text
Authorization: Bearer <IAM_TOKEN>           # IBM Cloud IAM
AuthInstanceId: <WX_DATA_INSTANCE_CRN>      # NOTE: lowercase 'd' in 'Id'
```

Get the IAM token:

```bash
IAM_TOKEN=$(curl -s -X POST https://iam.cloud.ibm.com/identity/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=urn:ibm:params:oauth:grant-type:apikey&apikey=$IBM_API_KEY" \
  | jq -r .access_token)

WXD_CRN=$(ibmcloud resource service-instance "$WXD_INSTANCE_NAME" \
  --output json | jq -r '.[0].crn')
```

## Resource map (cpdctl name → v3 path)

| cpdctl command | v3 REST path | Operation ID |
|---|---|---|
| `wx-data bucket create` | `POST /storage_registrations` | `create_storage_registration` |
| `wx-data bucket list` | `GET /storage_registrations` | `list_storage_registrations` |
| `wx-data bucket get` | `GET /storage_registrations/{id}` | `get_storage_registration` |
| `wx-data bucket delete` | `DELETE /storage_registrations/{id}` | `delete_storage_registration` |
| `wx-data bucket list-objects` | `GET /storage_registrations/{storage_id}/objects` | `list_storage_objects` |
| `wx-data bucket upload` | client-side S3 PUT | n/a |
| `wx-data engine create --type presto` | `POST /presto_engines` | `create_presto_engine` |
| `wx-data engine list --type presto` | `GET /presto_engines` | `list_presto_engines` |
| `wx-data engine attach --type presto` | `POST /presto_engines/{engine_id}/catalogs` | `add_presto_engine_catalogs` |
| `wx-data engine detach --type presto` | `DELETE /presto_engines/{engine_id}/catalogs/{id}` | `delete_presto_engine_catalogs` |
| `wx-data engine create --type spark` | `POST /spark_engines` | `create_spark_engine` |
| `wx-data engine attach --type spark` | `POST /spark_engines/{id}/catalogs` | `add_spark_engine_catalogs` |
| `wx-data sparkjob create` | `POST /spark_engines/{id}/applications` | `create_spark_engine_application` |
| `wx-data sparkjob list` | `GET /spark_engines/{id}/applications` | `list_spark_engine_applications` |
| `wx-data sparkjob get` | `GET /spark_engines/{engine_id}/applications/{id}` | `get_spark_engine_application` |
| `wx-data service create --type milvus` | `POST /milvus_services` | `create_milvus_service` |
| `wx-data ingestion create` | `POST /lhingestion/api/v1/ingestion/jobs` | `create_ingestion_job` |
| `wx-data database create` | `POST /database_registrations` | `create_database_registration` |
| `wx-data tablemaint create` | (multiple paths under `/catalogs/.../tables/{table}`) | various |

Schemas/tables management (`/catalogs/.../schemas/.../tables/...`) is best
done via SQL through a Spark application — there are REST endpoints but
they're geared toward metadata-only operations.

## ❗ No SQL execution endpoint exists in v3

Only:

- `POST /presto_engines/{id}/query_explain` — returns the EXPLAIN plan.
- `POST /presto_engines/{id}/query_explain_analyze` — EXPLAIN ANALYZE.
- Equivalent paths under `/prestissimo_engines/{id}/`.

To actually **execute** SQL you have three options:

1. **Presto wire protocol** directly on the engine pod
   (`https://<engine_host>:443/v1/statement` with Basic auth
   `ibmlhapikey_<account_id>:<api_key>`). Lite plans usually expose no
   external host, so this only works reliably on Enterprise. See
   `lessons-learned.md` 2026-05-19 "AMS_CANNOT_GET_TOKEN".
2. **Submit a Spark application** that runs `spark.sql("…")` (recommended
   on Lite). See `POST /spark_engines/{id}/applications` below.
3. **The watsonx.data web console** Query Workspace (always works
   because it bypasses external AMS).

This is a frequently-missed v3 gotcha — there is no `/queries` or
`/statements` route. The Presto Client REST API is *separate* from the
watsonx.data control-plane API.

## Recipe: register a COS bucket as a storage_registration

```bash
curl -X POST "https://us-south.lakehouse.cloud.ibm.com/lakehouse/api/v3/storage_registrations" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "AuthInstanceId: $WXD_CRN" \
  -H "Content-Type: application/json" \
  -d "$(jq -n --arg ak "$COS_HMAC_AK" --arg sk "$COS_HMAC_SK" \
        --arg bucket "wxd-dev-finance-${IBM_ACCOUNT_ID:0:8}" '
  {
    type:          "ibm_cos",
    managed_by:    "customer",
    display_name:  "wxd-dev-finance",
    description:   "Iceberg lakehouse - finance dev",
    region:        "us-south",
    associated_catalog: {
      catalog_name: "iceberg_finance",
      catalog_type: "iceberg",
      catalog_tags: ["env-dev","domain-finance"]
    },
    connection: {
      name:       $bucket,
      endpoint:   "https://s3.us-south.cloud-object-storage.appdomain.cloud",
      region:     "us-south",
      access_key: $ak,
      secret_key: $sk
    }
  }')"
```

Per the **`StorageRegistrationPrototype`** schema:

- `type` enum: `aws_s3 | minio | ibm_cos | ibm_ceph | adls_gen1 | adls_gen2 | google_cs | ozone | ibm_storage_scale | s3`
- `managed_by` enum: `ibm | customer`
- `description` is **required** (max 50 chars).
- `display_name` is **required** (3–128 chars, no `!@#$%^&*()=+:{}?<>'`).

Server-side validation that is **NOT** in OpenAPI:

- For `type=ibm_cos`, the `connection` must **omit** `auth_mode` and
  `provider` (returns `400 — AuthMode/Provider must be empty for this
  type of connector`).
- For `type=adls_gen2`, `connection.auth_mode` is required and must be
  `account_key` or `service_principal`.
- For `type=aws_s3`, you can include `provider` and `role_arn`.

Per the **`StorageCatalogPrototype`** schema:

- `catalog_name` regex: `^[a-zA-Z0-9_]+$` (no hyphens, no colons).
- `catalog_tags` regex per item: very permissive at v3 level —
  `^[a-zA-Z0-9~!@#$%^&*()_+=\[\]{}|;':"\`,./<>?\\=:\- ]*$` — but
  **cpdctl pre-validates with stricter `^[A-Za-z0-9 _-]+$`**. If you hit
  cpdctl's "must match" error, switch to direct curl.

## Recipe: attach a catalog to the Presto engine

```bash
curl -X POST "https://us-south.lakehouse.cloud.ibm.com/lakehouse/api/v3/presto_engines/${ENGINE_ID}/catalogs" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "AuthInstanceId: $WXD_CRN" \
  -H "Content-Type: application/json" \
  -d '{"catalog_names":["iceberg_finance"]}'
```

`catalog_names` regex per item: `^[a-zA-Z0-9\-_]+$` (no spaces, no colons).
Same body shape for `/spark_engines/{id}/catalogs` and
`/prestissimo_engines/{id}/catalogs`.

## Recipe: submit a Spark application

```bash
curl -X POST "https://us-south.lakehouse.cloud.ibm.com/lakehouse/api/v3/spark_engines/${SPARK_ENGINE_ID}/applications" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "AuthInstanceId: $WXD_CRN" \
  -H "Content-Type: application/json" \
  -d '{
    "application_details": {
      "application": "s3a://wxd-dev-finance-a0f7d9ce/Spark_Application/payments_e2e.py",
      "conf": {
        "spark.app.name": "payments_e2e",
        "spark.hadoop.wxd.apiKey": "Basic '"$(echo -n "ibmlhapikey_${IBM_ACCOUNT_ID}:${IBM_API_KEY}" | base64 | tr -d '\n')"'"
      }
    },
    "deploy_mode":     "cluster",
    "idempotency_key": "payments-e2e-2026-05-19"
  }'
```

The application file must already exist in COS (use `aws s3 cp` or
`ibmcloud cos object-put` with the HMAC creds, or `cpdctl wx-data bucket
upload`).

Per `SparkEngineApplicationPrototype`:

- `application_details` is **required**.
- `context_type` enum: `project | git_project | space`.
- `idempotency_key` lets you safely retry the same submission.

## Recipe: Lite-friendly ingestion (no Spark engine needed for files < 2 MB)

```bash
curl -X POST "https://us-south.lakehouse.cloud.ibm.com/lakehouse/api/v3/lhingestion/api/v1/ingestion/jobs" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "AuthInstanceId: $WXD_CRN" \
  -H "Content-Type: application/json" \
  -d '{
    "id": "ingest-payments-2026-05-19",
    "source": {
      "data_format":      "csv",
      "source_data_files":"s3a://wxd-dev-finance-a0f7d9ce/raw/payments.csv",
      "source_file_type": "csv"
    },
    "target": {
      "catalog_name": "iceberg_finance",
      "schema_name":  "raw",
      "table_name":   "payments"
    },
    "engine_id": "spark0",
    "execute_config": {
      "create_if_not_exists": true
    }
  }'
```

Per `IngestionJobPrototype`:

- `id`, `source`, `target` are **required**.
- `engine_id` is the **Spark** engine id (e.g. `spark0`). Even
  Lite-friendly ingestion uses the Spark engine under the hood for files
  ≥2 MB; for <2 MB IBM may route through a managed runner.
- This endpoint is what `cpdctl wx-data ingestion create` wraps.

## Recipe: get EXPLAIN for a query (the closest thing to "run SQL")

```bash
curl -X POST "https://us-south.lakehouse.cloud.ibm.com/lakehouse/api/v3/presto_engines/${ENGINE_ID}/query_explain" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "AuthInstanceId: $WXD_CRN" \
  -H "Content-Type: application/json" \
  -d '{
    "statement": "SELECT COUNT(*) FROM iceberg_finance.raw.payments WHERE paid_at >= DATE \"2026-01-01\""
  }'
```

Returns the plan. Useful in CI to verify a query is syntactically valid
and uses the catalogs you expect, without actually running it.

## Frozen-account behavior (cross-link)

When `jwt.account.frozen == true`:

- `GET` endpoints all work.
- `POST /storage_registrations`, `POST /catalogs/...`, `POST /presto_engines/.../catalogs` all work.
- `POST /spark_engines/{id}/applications` returns **HTTP 500**.
- `POST /lhingestion/api/v1/ingestion/jobs` likely fails.
- `POST /milvus_services` likely fails on create.

See `lessons-learned.md` 2026-05-19 entry on `account.frozen` for the
JWT diagnostic and the PAYG upgrade fix.

## SDK fallback (when curl is too much)

The Python `ibm-watsonxdata` package (currently v0.8.0, v2 API) covers
most endpoints. It's safe to use for `list_*`, `create_storage_registration`,
`create_spark_engine_application`, `create_ingestion_jobs` — the v2 → v3
upgrade preserved most operation names. Be alert to:

- Some v3-only fields (e.g. `idempotency_key` on Spark) may not exist in
  the v2 SDK builder methods — you'd need to pass them via raw HTTP.
- The SDK pins `BaseService` `service_url = .../api/v2` — change to v3
  manually:

```python
from ibm_watsonxdata.watsonx_data_v2 import IbmWatsonxData
client = IbmWatsonxData(authenticator=auth)
client.set_service_url("https://us-south.lakehouse.cloud.ibm.com/lakehouse/api/v3")
```

When the v3 SDK lands (`watsonx_data_v3.py`), prefer that.

## Update cadence

The OpenAPI spec in this folder is a **snapshot**. To refresh:

```bash
curl -fsSL https://cloud.ibm.com/apidocs/watsonxdata-v3.json \
  -o ~/.agents/skills/watsonx-data-fabric/v3-api/watsonxdata-v3.openapi.json
date -u +%Y-%m-%dT%H:%M:%SZ \
  > ~/.agents/skills/watsonx-data-fabric/v3-api/SNAPSHOT_DATE
```

Diff the new spec against the snapshot to spot breaking changes:

```bash
git diff ~/.agents/skills/watsonx-data-fabric/v3-api/watsonxdata-v3.openapi.json
```

Run this monthly or before any major data-fabric change.
