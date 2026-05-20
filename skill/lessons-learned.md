# Lessons Learned — Running Log

A chronological record of every non-obvious thing we discovered while
actually driving the watsonx data fabric from the CLI. Each entry is dated
and includes the **exact error**, the **diagnostic command** that revealed
the root cause, and the **fix**. The goal is that the second time you see
the same failure you spend 30 seconds, not 30 minutes.

Append new entries at the top. Keep them terse.

---

## 2026-05-19 — Session retrospective: the operating model that worked

This session built the full skill (technical + sales) + provisioned a
Lite watsonx.data instance + hit and documented every gotcha below.
Preserving the **working rhythm** that made it productive, so future
sessions adopt it:

1. **Discover before guessing.** `cpdctl <cmd> --help`,
   `ibmcloud catalog service <name>`, decode the JWT, fetch the
   OpenAPI. Solved more bugs than any speculative fix.
2. **Lessons-learned as a live file** — every non-obvious finding
   gets a dated entry here *immediately*. Future sessions never have
   to re-discover.
3. **Patch the skill as we learn.** When we discovered `lakehouse-lite`
   wasn't `lite`, we patched `watsonx-data/watsonx-data.md` in the
   same turn. No "I'll come back to it."
4. **Verify-before-trust for secrets.** The `ibm-env.sh` validator
   refuses values that look like the IBM key *name* (e.g.,
   `cpd-apikey-IBMid-...-Z`) — a paste-mistake we hit and now can
   never repeat.
5. **Save snapshots of external sources.** `v3-api/watsonxdata-v3.openapi.json`
   is frozen; diff against future fetches to spot breakage.
6. **Sales + technical in one skill.** Technical credibility is
   what makes the sales pitch land in an enterprise SME interview.
   Splitting them across two skills loses the integration.
7. **Project-local SESSION-STATE.md + global skill.** The skill holds
   durable cross-project knowledge; the project's `SESSION-STATE.md`
   holds ephemeral "what's provisioned right now" state. Future
   sessions read SESSION-STATE.md first to ground themselves, then
   work in the global skill.
8. **Don't fight Lite-plan limitations.** External Presto auth, Spark
   recreate, billable AI inference all fail on Lite trial. Document
   the limitation, pivot the demo to console-based or move to
   Enterprise. Spending hours debugging Lite quirks is unproductive.

---

## 2026-05-19 — v3 OpenAPI audit: confirmed gaps and corrections

Fetched the official v3 OpenAPI spec from
`https://cloud.ibm.com/apidocs/watsonxdata-v3.json` (1.7 MB,
`openapi: 3.0.0`, `info.version: 3.0.0`,
`basePath: https://region.lakehouse.cloud.ibm.com/lakehouse/api/v3`)
and cross-checked it against the skill. Snapshot saved to
`v3-api/watsonxdata-v3.openapi.json`.

**Confirmed by the spec** (we were already right):

- No SQL execution endpoint exists in v3 — only `query_explain` and
  `query_explain_analyze`. Run SQL via Spark applications, Presto wire
  protocol on the engine pod, or the console.
- Auth headers are `Authorization: Bearer <iam>` + `AuthInstanceId:
  <crn>` (note: lowercase `d` in `Id`, NOT `AuthInstanceID`).
- Async provisioning needs polling — spec marks `state` as a property,
  not a sync confirmation.

**Corrections / clarifications based on spec**:

1. The official resource name is `storage_registrations`, not `buckets`.
   `cpdctl wx-data bucket *` is a friendly alias mapping to
   `POST /storage_registrations`. Same object.
2. `StorageCatalogPrototype.catalog_tags` in v3 has a *very permissive*
   regex that **does allow colons**. The `^[A-Za-z0-9 _-]+$` rejection
   we hit is **cpdctl client-side**, not server-side. To pass colons,
   use direct curl.
3. `StorageDetails.auth_mode` and `StorageDetails.provider` exist in the
   schema with examples — but **server-side conditional validation**
   rejects them when `type=ibm_cos`. The OpenAPI spec does NOT encode
   this constraint; you only learn it from the 400 error.
4. `IngestionJobPrototype` requires `id`, `source`, `target`. The
   endpoint is `POST /lhingestion/api/v1/ingestion/jobs` (note this is
   NOT under `/v3`; it's a sub-service path mounted alongside).
5. Catalog-attach body is `{"catalog_names":[...]}` with regex
   `^[a-zA-Z0-9\-_]+$` per entry — explains why `iceberg_finance` works
   but `iceberg:finance` wouldn't.
6. Python SDK package `ibm-watsonxdata` is **still v2** (release 0.8.0,
   July 2025; predates v3 GA in watsonx.data 2.2.1, Sept 2025). For now,
   either patch the SDK service_url to v3 or call REST directly.

Update cadence: re-fetch the OpenAPI spec monthly. Diff against the
snapshot in `v3-api/` to spot breaking changes before they bite a
recipe.

---

## 2026-05-19 — **`account.frozen: true`** = silent failures on every billable op

**Symptom matrix** that finally pointed to the root cause:

| Op | Behavior | Hint |
|---|---|---|
| `ibmcloud login` / IAM token | works | reads pass |
| `ibmcloud resource service-instance-create lakehouse lite` | works | Lite is free-tier |
| `cpdctl wx-data bucket create` | works | metadata-only |
| `cpdctl wx-data engine create --type spark` | **HTTP 500** | needs runtime quota |
| `cpdctl wx-data sparkjob create` | uploads to COS, then 500 | needs runtime quota |
| `POST /ml/v1/text/generation` | **TCP open, no HTTP response, 25s timeout** | pay-per-token blocked |
| `GET /ml/v1/foundation_model_specs` | works | catalog read |

The pattern: **reads + free metadata = ok; anything that would meter or
schedule compute = silent failure.**

**Diagnosis**: decode the IAM JWT and inspect the `account` claim.

```bash
IAM_TOKEN=$(curl -s -X POST https://iam.cloud.ibm.com/identity/token \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  -d "grant_type=urn:ibm:params:oauth:grant-type:apikey&apikey=$IBM_API_KEY" \
  | jq -r .access_token)
PAYLOAD=$(echo "$IAM_TOKEN" | cut -d. -f2)
case $((${#PAYLOAD} % 4)) in 2) PAYLOAD="${PAYLOAD}==";; 3) PAYLOAD="${PAYLOAD}=";; esac
echo "$PAYLOAD" | tr '_-' '/+' | base64 -d | jq '.account'
# {
#   "valid": true,
#   "bss": "<account_id>",
#   "frozen": true     ← THIS
# }
```

A `true` value here means the account is in **frozen** state. Common
causes on TRIAL accounts:
- Trial expired or RU quota exhausted in another service.
- Credit card never added, and 30-day Lite trial window for ANY service
  triggered a global freeze.
- IBM Compliance / fraud review pending on a brand-new account.

**Fix**: upgrade to **Pay-as-you-go** in the IBM Cloud console:
`https://cloud.ibm.com/billing/payment` → Add credit card. Upgrade is
free (you only pay for what you use beyond Lite tiers). The freeze
clears within minutes after a successful card-on-file event.

**Why this took a while to notice**: IBM doesn't return an error for
these calls — they 500 or hang. There is no `403 account_frozen`
response. Always check `account.frozen` in the JWT *first* when
Lite operations work but anything billable doesn't.

---

## 2026-05-19 — Lite plan Spark engine: backend-controlled, CLI provisioning is unreliable

**Symptom**: after deleting the auto-provisioned `spark0` (status
`bucket_missing`) and recreating with `cpdctl wx-data engine create
--type spark --origin native --spark-home-bucket-name <bucket>
--spark-scale-config '{"node_type":"small","number_of_nodes":1}'`, the
backend returns `500 Internal Server Error` consistently.
Submitting a `sparkjob create` to the original `spark0` also returns
`Internal Server Error` even though the script file uploads fine to COS.

**Diagnosis**: the Lite plan auto-provisions one Spark engine but it
appears to be tightly bound to a hidden IBM-managed staging bucket. The
backend rejects external attempts to recreate the engine with a
user-owned bucket and rejects job submissions when the engine is in
`bucket_missing`. This is consistent with IBM docs that describe Lite as
"console-first" — the wizard performs extra orchestration the API does
not.

**Fix**: drive Lite Spark from the **web console**
(`https://us-south.lakehouse.cloud.ibm.com` → Infrastructure manager →
your Spark engine → Applications → New). On **Enterprise**, the
`cpdctl wx-data engine create --type spark --origin native` flow works
as documented; on **CP4D Software** it works with `--spark-home-volume-*`.

For automation that *must* run from CLI today on Lite, the recommended
path is `cpdctl wx-data ingestion create` (which uses the Lite-friendly
Lightweight Ingest path for files <2 MB and an internal Spark for
larger files). That endpoint hides the engine-provisioning details.

---

## 2026-05-19 — Direct Presto `/v1/statement` returns `AMS_CANNOT_GET_TOKEN` on a Lite instance

**Symptom**: `HTTP 401 — AMSAccessDeniedException{amsErrorCode=AMS_CANNOT_GET_TOKEN:65630} ... Invalid user credential` when POSTing to
`https://<presto-host>:443/v1/statement` with valid IBM Cloud IAM API key,
regardless of whether username was `ibmlhapikey_<account>`, `ibmlhapikey`,
or `ibmlhtoken_<account>`.

**Diagnosis**:
- The IAM key itself **is** valid — `POST /identity/token` exchanges fine.
- `cpdctl wx-data access-control list-access` confirms the user is
  `admin` on the engine AND the catalog.
- The engine's `External Host Name` field is **empty** — only the
  internal `Host Name` (`<guid>.wxd.<cluster>.lakehouse.ibmappdomain.cloud`)
  is exposed. On Lite, the internal hostname's AMS sidecar appears to
  reject IAM keys from outside the IBM data-plane network.

**Fix / workaround**:
- For ad-hoc SQL on Lite, use the **web console** Query Workspace at
  `https://us-south.lakehouse.cloud.ibm.com` (it tunnels through an
  AMS that does accept the cookie).
- For automated SQL, **submit a Spark application via
  `cpdctl wx-data sparkjob create`**. The Spark engine can do anything
  Presto can (CREATE SCHEMA, CREATE TABLE, INSERT, SELECT) and is
  designed to run from outside the data plane.
- On **Enterprise** plans, request a public external endpoint when
  provisioning (`vpe_required=false` + connection-info page); then the
  Medium-article curl path works.

**Open question**: there may be a setting via
`cpdctl wx-data engine update` (not present in 1.8.217) or the v3 API to
enable an external endpoint on Lite. None found yet — IBM documentation
lists this as a Lite limitation.

---

## 2026-05-19 — `cpdctl wx-data service monitor` is a stats tool, NOT a generic query executor

**Symptom**: looked promising (`monitor - Execute a query.`) but its
`--query-type` only accepts `stats` or `qhmm` — it runs pre-baked
introspection queries against the engine's metadata, not user SQL.

**Fix**: there is no `cpdctl wx-data query` command in 1.8.217. Use
Spark applications for programmatic SQL, the console for interactive SQL,
or a JDBC client (DBeaver, dbt) for tools that already speak Presto wire.

---

## 2026-05-19 — Lite Presto engine starts attached to `sample_data` only

**Symptom**: After provisioning, your freshly-registered catalog
(`iceberg_finance`) is in the bucket list but Presto cannot query it.

**Diagnosis**: `cpdctl wx-data engine list --type presto --name presto --output json`
shows `"Associated Catalogs": ["sample_data"]` — the new catalog wasn't
auto-attached.

**Fix**:

```bash
cpdctl wx-data engine attach \
  --instance-id "$WX_DATA_INSTANCE_CRN" \
  --id presto150 --type presto \
  --catalog-names iceberg_finance
```

Note the flag is `--catalog-names` (plural), not `--catalog-name`. The
`--engine-id` flag is `--id`, not `--engine-id`. Spark and Prestissimo
engines need separate `attach` calls.

---

## 2026-05-19 — `cpdctl wx-data catalog list` rejects `--instance-id`

**Symptom**: `unknown flag: --instance-id` when listing catalogs, even
though `bucket list` and `engine list` both accept it.

**Diagnosis**: in `cpdctl` 1.8.217 the `catalog list` command resolves the
instance from the profile only; it does not have an `--instance-id` flag.

**Fix**: set the instance once in the profile, then call without the flag.

```bash
cpdctl config profile set wx --wx-data-instance-id "$WX_DATA_INSTANCE_CRN"
cpdctl wx-data catalog list
```

You can still see the catalog via `bucket list`'s `Associated Catalogs`
column, which is often enough.

---

## 2026-05-19 — `cpdctl wx-data bucket create` rejects `auth_mode` and `provider` for `ibm_cos`

**Symptom**: `400 Bad Request — AuthMode must be empty for this type of
connector` (and then `Provider must be empty...` after fixing the first).

**Diagnosis**: those two fields are *type-specific*. The help text shows
them in the IBM COS example, but the API only accepts them for ADLS
(`auth_mode`) and generic S3 (`provider`).

**Fix**: for `--type ibm_cos`, the `--connection` JSON should contain only
`name`, `endpoint`, `region`, `access_key`, `secret_key`. Omit
`auth_mode`, `provider`, `account_name`, `container_name`, etc.

---

## 2026-05-19 — Catalog tags can't contain `:`

**Symptom**: `validation failure list: associated_catalog.catalog_tags.0
in body should match '^[A-Za-z0-9 _-]+$'`

**Fix**: replace colons with hyphens. `"env:dev"` → `"env-dev"`. Common
Kubernetes-style tags don't pass — use a flat naming convention here.

---

## 2026-05-19 — Lite plan provisioning syntax

**Symptom**: `[400, Bad Request] Invalid lakehouse parameters provided`
with no detail on which parameter was wrong.

**Diagnosis**:
- Plan name must be `lakehouse-lite`, not `lite` (the CLI shorthand the
  generic IBM Cloud docs imply).
- `datacenter` is **required** (even though no error message says so).
- `use_case` must be `"ai"`, not `"generative_ai"` despite what the 2.3
  release notes say.

**Diagnostic**:

```bash
ibmcloud catalog service lakehouse        # shows all valid plans + datacenters
```

**Fix**:

```bash
ibmcloud resource service-instance-create wxd-dev \
  lakehouse lakehouse-lite us-south -g Default \
  -p '{"datacenter":"ibm:us-south:dal","use_case":"ai"}'
```

Valid `datacenter` values, by region:
- `us-south`  → `ibm:us-south:dal` or `aws:us-west-2`
- `eu-de`     → `ibm:eu-de:fra`
- `jp-tok`    → `ibm:jp-tok:tok`
- `us-east`   → check `ibmcloud catalog service lakehouse`
- `au-syd`, `ca-tor` → MCSP plan (`lakehouse-enterprise-mcsp`), not Lite.

---

## 2026-05-19 — IBM Cloud "API key" pasted into `.env.ibm` is the **name**, not the secret

**Symptom**: `BXNIM0415E - Provided API key could not be found`.

**Diagnosis**: the user pasted `cpd-apikey-IBMid-EXAMPLE-2026-05-19T13:20:16Z`
which is the auto-generated **name** the IBM Cloud console assigns to a key,
not the secret (the secret is only shown once, behind a "Show" button).

**Diagnostic** (from the loader, before any IAM round-trip):

```bash
# The loader now refuses any value starting with "cpd-apikey-" or "IBMid-".
source ./scripts/ibm-env.sh
```

**Fix**: create the key via CLI so the JSON file gets the full payload
including the secret:

```bash
ibmcloud login --sso -r us-south
ibmcloud iam api-key-create datafabric-runtime \
  -d "Runtime ops" --file ./.env.ibm
chmod 600 ./.env.ibm
```

---

## 2026-05-19 — `--no-region` and `-r us-south` are mutually exclusive in `ibmcloud login`

**Symptom**: when both flags are present, `ibmcloud login` silently dumps
the help text instead of authenticating.

**Fix**: drop `--no-region`. The `-r <region>` already targets a region.

---

## 2026-05-19 — `ibmcloud` direct binary downloads use version-pinned URLs

**Symptom**: `curl ... binaries/IBM_Cloud_CLI_macos_arm64.tgz → 404`.

**Diagnosis**: the `/latest/` symlink path doesn't exist on
`download.clis.cloud.ibm.com` for binary archives. You must pin the version.

**Fix**:

```bash
# Pin a known good version
curl -fsSL "https://download.clis.cloud.ibm.com/ibm-cloud-cli-dn/2.43.0/binaries/IBM_Cloud_CLI_2.43.0_macos_arm64.tgz" -o ibmcloud.tgz
```

Latest versions: <https://github.com/IBM-Cloud/ibm-cloud-cli-release/releases>

---

## 2026-05-19 — `cpdctl` tarball needs `-C <dir>` extraction

**Symptom**: `tar -xzf cpdctl.tgz` fails with `Can't restore time:
Permission denied` when extracting into a directory like `/tmp` that the
user owns but with a different group.

**Fix**: always extract into a fresh subdirectory you own outright:

```bash
mkdir -p /tmp/cpdctl-extract
tar -xzf cpdctl.tgz -C /tmp/cpdctl-extract
cp /tmp/cpdctl-extract/cpdctl ~/.local/bin/
```

---

## Patterns

### P1. Idempotent provisioning
Every recipe in this skill assumes you might run it twice. Guard
`service-instance-create` with a check:

```bash
ibmcloud resource service-instances --service-name lakehouse --output json \
  | jq -e --arg n "$WXD_INSTANCE_NAME" '.[]|select(.name==$n)' \
  >/dev/null \
  || ibmcloud resource service-instance-create "$WXD_INSTANCE_NAME" ...
```

Or rely on the broker's `409 Conflict` (it's safe) and `|| true`.

### P2. Async provisioning needs polling
COS instances flip to `active` in seconds, but watsonx.data Lite takes
~60–120s. Always poll, never assume the next command will succeed:

```bash
for i in $(seq 1 30); do
  s=$(ibmcloud resource service-instance "$NAME" --output json \
       | jq -r '.[0].state')
  [[ "$s" == active ]] && break
  [[ "$s" == failed ]] && { echo FAILED; exit 1; }
  sleep 10
done
```

### P3. CRN vs GUID
- IBM Cloud platform APIs (Resource Controller, IAM): **GUID** is fine.
- `cpdctl --instance-id` on SaaS / Cloud: **CRN** is required for some
  commands (notably `wx-data bucket create`), GUID for others.
- Always export both and try GUID first; if you get
  `instance not found`, retry with CRN.

```bash
export WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance "$NAME"  --output json | jq -r '.[0].guid')
export WX_DATA_INSTANCE_CRN=$(ibmcloud resource service-instance "$NAME" --output json | jq -r '.[0].crn')
```

### P4. Never let secrets land on stdout
Three offenders that frequently print HMAC keys or service-ID API keys:

1. `ibmcloud resource service-key-create` — always pipe `--output json`
   into a `chmod 600` file.
2. `ibmcloud iam api-key-create` — always pass `--file ./key.json`.
3. `cpdctl wx-data bucket create --connection '{...inlined secrets...}'` —
   build the JSON via `jq -n --arg`, which keeps args out of `ps`.

```bash
ibmcloud resource service-key-create cos-hmac Writer \
  --instance-name CloudObjectStorage \
  --parameters '{"HMAC":true}' --output json > .cos-hmac.json
chmod 600 .cos-hmac.json
echo ".cos-hmac.json" >> .gitignore
```

### P5. Discover before you guess
Two commands save hours when a recipe stops working between releases:

```bash
ibmcloud catalog service <service>          # plans + parameters
cpdctl <command> --help                     # current flag names + JSON shape
```

The `cpdctl` flag names drift between minor releases (`register` →
`create`, `--bucket-name` → `--display-name`); always check.

### P6. Sample-data freebies
A fresh watsonx.data Lite instance auto-attaches a **read-only** sample
catalog (currently `sample_data` on a `us-south-sample-data` bucket) with
GoSales / TPC data. Great for smoke-testing Presto without writing any
data of your own. Don't try to write to it.

### P7. SQL execution paths, ranked by where they actually work
| Path | Lite | Enterprise | Software | Notes |
|---|---|---|---|---|
| Web console Query Workspace | ✅ | ✅ | ✅ | Always works; uses cookie auth bypassing AMS-from-outside issue. |
| Spark job via `cpdctl wx-data sparkjob create` | ✅ | ✅ | ✅ | Best automation path on Lite. Spark can DDL + DML + SELECT. |
| Direct Presto `/v1/statement` curl | ⚠️ Lite often 401s (AMS) | ✅ | ✅ | Needs external host name; not exposed by default on Lite. |
| JDBC (DBeaver / dbt) | ⚠️ Lite often 401s | ✅ | ✅ | Same constraint as direct Presto. |
| MCP server (`cpdctl wx-data service create --service-type mcp_server`) | not yet in Lite | ✅ (2.3.1+) | ✅ (2.3.1+) | Best for agent-driven SQL. |

**Default to Spark for automation, console for exploration.**

---

## Open questions / TODO

- [ ] Find the canonical SaaS list of `cpdctl wx-data` subcommands per
      release (current best source: `cpdctl wx-data --help`).
- [ ] Determine when `--instance-id` accepts GUID vs CRN per subcommand
      (no clear doc — `bucket create` needed CRN, `bucket list` accepted
      either, `catalog list` accepts neither).
- [ ] Document the exact RU cost of each engine in the Lite plan so we can
      predict the 30-day window better.
