# Session State Template

This file is the **resume point** for any future agent session working
on the IBM watsonx data fabric. It captures what's currently provisioned
in *your* IBM Cloud account + what's blocked + what to do next.

**For new clones of this repo**: this is a template. Replace
`<placeholders>` with your actual values, or run
`./scripts/ibm-verify.sh` once to discover them automatically.

---

## TL;DR

After cloning + running `./scripts/ibm-verify.sh` for the first time,
fill in the section below with whatever resources you've provisioned.
The original author kept a private copy in their other project so the
template here stays generic.

## What's provisioned in IBM Cloud

| Resource | Name | GUID/CRN | Region | State | Plan |
|---|---|---|---|---|---|
| Cloud Object Storage | `<your-cos>` | `<crn>` | global | active | (`lite` or `standard`) |
| COS bucket | `<bucket-name>` | — | `<region>` | active | Smart |
| COS HMAC service-key | `cos-hmac` | `<key-id>` | global | active | Writer role |
| watsonx.data | `<your-wxd>` | `<guid>` | `<region>` | active | `lakehouse-lite` or `lakehouse-enterprise` |
| Iceberg catalog | `<catalog-name>` | — | `<region>` | active | linked to bucket above |
| Presto engine | `presto<N>` | host `<engine_host>:443` | `<region>` | RUNNING | (auto-provisioned by Lite, or sized for Enterprise) |
| Spark engine | `spark<N>` | — | `<region>` | active or `bucket_missing` | (see lessons-learned for Lite Spark quirks) |
| Milvus | `milvus` | — | `<region>` | active | starter (Lite) or sized (Enterprise) |
| watsonx.ai (Watson ML) | `<your-wxai>` | `<guid>` | `<region>` | active | `lite` or `v2-standard` |
| watsonx project | `<project-name>` | `<project-id>` | — | active | — |

---

## Common blockers (and how to unblock)

### 🚧 Account `frozen` flag

If `jwt.account.frozen == true`, billable ops silently fail:

| Operation | Status |
|---|---|
| Read operations (list, get) | ✅ works |
| Lite-plan resource provisioning (free) | ✅ works |
| `POST /ml/v1/text/generation` (watsonx.ai inference) | ❌ 25s timeout, no response |
| `cpdctl wx-data engine create --type spark` | ❌ HTTP 500 |
| `cpdctl wx-data sparkjob create` | ❌ HTTP 500 |

**Unblock**: go to <https://cloud.ibm.com/billing/payment> → Add credit
card. The freeze clears within ~5 minutes. Re-verify:

```bash
./scripts/ibm-verify.sh
# Look for: "✓ Account NOT frozen (billable ops should work)."
```

See [`skill/lessons-learned.md`](skill/lessons-learned.md) entry
"2026-05-19 — `account.frozen: true`" for full diagnosis.

### 🚧 Lite Spark engine `bucket_missing`

After PAYG upgrade, recreate the Spark engine with an explicit home
bucket:

```bash
source ./scripts/ibm-env.sh login
export PATH="$HOME/.local/bin:$PATH"
WXD_CRN=$(ibmcloud resource service-instance "<your-wxd>" --output json | jq -r '.[0].crn')

cpdctl wx-data engine delete --instance-id "$WXD_CRN" --type spark --id <old-spark-id> || true

cpdctl wx-data engine create \
  --instance-id "$WXD_CRN" \
  --type spark --origin native --spark-version 3.5 \
  --display-name spark_etl \
  --spark-home-bucket-name "<your-bucket>" \
  --spark-scale-config '{"node_type":"small","number_of_nodes":1}'
```

---

## Resume here — typical next steps

### First-time setup

1. **Install the CLI toolkit** — see [`scripts/README.md`](scripts/README.md)
2. **Create an IBM Cloud API key** and save to `.env.ibm`:
   ```bash
   cp .env.ibm.sample .env.ibm
   ibmcloud login --sso -r us-south
   ibmcloud iam api-key-create datafabric-runtime \
     -d "Runtime ops" --file .env.ibm
   chmod 600 .env.ibm
   ```
3. **Verify everything works**:
   ```bash
   source ./scripts/ibm-env.sh login
   ./scripts/ibm-verify.sh
   ```
4. **Provision a free Lite-plan watsonx.data instance** — see
   [`skill/recipes.md`](skill/recipes.md) R1.

### Production / Enterprise path

1. Upgrade to **Pay-As-You-Go** (no card charged until you exceed Lite
   tiers).
2. Provision **Enterprise plan** instead of Lite — see
   [`skill/recipes.md`](skill/recipes.md) R5 (Terraform).
3. Layer in **watsonx.data intelligence** for governance — see
   [`skill/knowledge-catalog/knowledge-catalog.md`](skill/knowledge-catalog/knowledge-catalog.md).
4. Layer in **watsonx.data integration** for ETL/CDC/streaming — see
   [`skill/datastage-dv/datastage-dv.md`](skill/datastage-dv/datastage-dv.md).
5. Layer in **Confluent** (now IBM-owned, March 2026) for real-time —
   see [`skill/sales-enablement/04-streaming.md`](skill/sales-enablement/04-streaming.md).
6. Layer in **watsonx.ai** for foundation-model inference + RAG — see
   [`skill/watsonx-ai/watsonx-ai.md`](skill/watsonx-ai/watsonx-ai.md).

### Maintenance

- **Refresh the v3 OpenAPI snapshot monthly**:
  ```bash
  curl -fsSL https://cloud.ibm.com/apidocs/watsonxdata-v3.json \
    -o skill/v3-api/watsonxdata-v3.openapi.json
  date -u +%Y-%m-%dT%H:%M:%SZ > skill/v3-api/SNAPSHOT_DATE
  ```
- **Refresh mobile docs** after any skill edit:
  ```bash
  ./scripts/build-mobile-docs.sh
  ```

---

## Environment variables to know

Set automatically by `source ./scripts/ibm-env.sh`:

```bash
IBM_API_KEY               # from .env.ibm (44-char IBM Cloud platform key)
IBM_REGION=us-south       # override before sourcing if you're elsewhere
IBM_RESOURCE_GROUP=Default
```

After login, derive these (done automatically by `ibm-verify.sh`):

```bash
IBM_ACCOUNT_ID=$(ibmcloud account show --output json | jq -r .account_id)
WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance "<your-wxd>" --output json | jq -r '.[0].guid')
WX_DATA_INSTANCE_CRN=$(ibmcloud resource service-instance "<your-wxd>" --output json | jq -r '.[0].crn')
```

---

## Reference: regions + datacenter values

| IBM Cloud region | `datacenter` parameter | Notes |
|---|---|---|
| `us-south` | `ibm:us-south:dal` or `aws:us-west-2` | Dallas; richest feature set |
| `us-east` | `ibm:us-east:wdc` | Washington DC |
| `eu-de` | `ibm:eu-de:fra` | Frankfurt |
| `eu-gb` | `ibm:eu-gb:lon` | London |
| `jp-tok` | `ibm:jp-tok:tok` | Tokyo |
| `au-syd` | (MCSP plan) | Sydney — use `lakehouse-enterprise-mcsp` |
| `ca-tor` | (MCSP plan) | Toronto — use `lakehouse-enterprise-mcsp` |
