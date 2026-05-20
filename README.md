<p align="center">
  <img src=".github/banner.png" alt="IBM Bob the Builder — multi-model orchestration, embedded security, deep system awareness" width="100%"/>
</p>

# 🦺 ibm-bob-the-builder

> **Can we build it on IBM watsonx? Yes we can.**

A complete, opinionated, agent-ready skill for building anything on the
**IBM watsonx data fabric** — lakehouse, governance, integration, AI, and
streaming — from the command line, with copy-pasteable recipes, real
gotchas documented, and sales-enablement prep for the Product Sales SME
role at IBM.

## Why IBM Bob

With **multi-model orchestration**, **embedded security**, and **deep
system awareness**, IBM Bob enables teams to coordinate change across
tools, teams and environments. It helps unlock productivity gains while
balancing cost, quality and performance:

### 🚀 More engagement

Remove friction, automate the busywork and let developers focus on
building while preserving the control, flexibility and reliability they
expect from serious developer tools.

### 🎯 More outcomes

Shift from isolated AI tools to coordinated, end-to-end delivery by
applying agentic workflows across the SDLC to accelerate modernization,
testing and deployment at scale.

### 🔐 More trust

Embed security and governance directly into development workflows with
prompt normalization, sensitive data detection and continuous policy
enforcement to reduce AI risk as systems evolve.

### ⚙️ More efficiency

Gain real-time visibility into AI usage and budgets to align spend with
outcomes, while optimizing cost, performance and accuracy through
multi-model orchestration — dynamically routing each task to the right
model without trial and error or lock-in.

## Proof points

| Metric | Result |
|---|---|
| **≈90% faster delivery** | 30 days → ~3 days |
| **160+ hours saved** | through automated refactoring |
| **Zero defects** | post-deployment |

## Architecture

```
                  IBM watsonx Data Fabric
                          │
   ┌──────────────┬───────┴────────┬────────────────┬──────────────┐
   │              │                │                │              │
 watsonx.data  watsonx.data    watsonx.data      Confluent      watsonx.ai
 (Iceberg      intelligence    integration       (Kafka,        (foundation
  lakehouse:   (governance,    (DataStage +      Tableflow →    models,
  Presto +     lineage,        StreamSets +      Iceberg →      RAG via
  Spark +      data quality,   CDC + obs +       watsonx.data,  Milvus,
  Milvus)      data products)  unstructured)     IBM-owned      factsheets)
                                                  Mar 2026)
```

## What's inside

| Folder | What you'll find |
|---|---|
| [`skill/`](skill/) | The **21-document watsonx data fabric skill**. Drop into `~/.agents/skills/` and it auto-loads in any Claude / Pi session that mentions IBM, watsonx, lakehouse, etc. |
| [`scripts/`](scripts/) | IBM Cloud CLI toolkit: `ibm-env.sh` (key loader + sanity checks), `ibm-verify.sh` (8-step smoke test that catches the *frozen-account* trap), `build-mobile-docs.sh` (MD → iPhone HTML/EPUB), a PySpark Iceberg job, and more. |
| [`mobile/`](mobile/) | Pre-built iPhone-friendly versions of the entire skill — `watsonx-data-fabric.html` (Safari, dark-mode, offline), `.epub` (Apple Books), `.md` (any markdown reader). Tap and read. |
| [`SESSION-STATE.md`](SESSION-STATE.md) | Template for tracking what's provisioned in your IBM Cloud account + open work. Used as the resume point for any future agent session. |
| [`CLAUDE.md`](CLAUDE.md) | Bootstrap file so a fresh AI agent (Claude, Pi, anything reading project context) knows what this repo is and where to start. |

## Quick start

### Build the lakehouse end-to-end (10 minutes)

```bash
git clone https://github.com/slysik/ibm-bob-the-builder.git
cd ibm-bob-the-builder

# 1. Install the IBM CLI toolkit (one-time, ~3 min)
#    See scripts/README.md for the exact commands.

# 2. Drop your IBM Cloud API key into .env.ibm
cp .env.ibm.sample .env.ibm
# Then: ibmcloud iam api-key-create datafabric-runtime -d "Runtime ops" --file .env.ibm
chmod 600 .env.ibm

# 3. Log in + verify everything
source ./scripts/ibm-env.sh login
./scripts/ibm-verify.sh

# 4. Provision a free Lite-plan watsonx.data instance
#    See skill/recipes.md → Recipe R1 (greenfield in one script)
```

### Read the docs on your iPhone

```bash
# Option A: open the pre-built HTML
open mobile/watsonx-data-fabric.html

# Option B: AirDrop or iCloud the file to your iPhone
# → tap in Files → opens in Safari, dark-mode aware, fully offline
# → "Add to Home Screen" for a one-tap app icon
```

### Load the skill into your agent

```bash
# Copy to your global skills directory; auto-loads via find-skills in any
# Pi or Claude Code session whenever IBM/watsonx topics come up.
cp -R skill/ ~/.agents/skills/watsonx-data-fabric/
```

## What you can build with this

### Technical (any role)

- ✅ Provision a watsonx.data Lite or Enterprise lakehouse from the CLI
- ✅ Register IBM COS / S3 / ADLS / GCS buckets as Iceberg catalogs
- ✅ Attach Presto, Spark, Milvus engines to your catalogs
- ✅ Submit Spark applications (ETL, Iceberg maintenance, RAG embedding)
- ✅ Drive watsonx.data via the v3 REST API directly (curl-only, no SDK)
- ✅ Run foundation-model inference on watsonx.ai (Granite, Llama, Mistral)
- ✅ Build RAG over Iceberg with Milvus vectors
- ✅ Wire DataStage / StreamSets / Data Replication / Databand
- ✅ Hook Confluent Tableflow into watsonx.data for zero-copy streaming analytics

### Sales SME (Product Sales SME, Data Platform role)

- ✅ Score 60-second pitches across all 4 pillars
- ✅ Handle objections from Snowflake / Databricks / Informatica / Collibra / MSK / Redpanda etc.
- ✅ Run a 4-week IBM Value Assessment with template TCO models
- ✅ Tune talk tracks to CDO, CFO, CTO, Data Engineer, Architect, LOB leader
- ✅ Build a Southeast US territory plan with 30 named Fortune-1000 accounts
- ✅ Hit IBM Level-3 certification in 90 days with a sequenced badge plan
- ✅ Walk into a Product Sales SME interview with pre-written STAR stories

## Why this exists

Three reasons.

**1. The IBM data portfolio rebranded 4 times in 18 months.**
IKC → watsonx.data intelligence. DataStage + StreamSets + Databand + Data
Replication → watsonx.data integration. Confluent acquired March 2026.
The docs are scattered across `ibm.com/products/*`, `cloud.ibm.com/docs`,
`ibm.com/docs/en/*`, blog posts, and GitHub. **This repo consolidates the
field-tested knowledge into one navigable skill.**

**2. The CLI documentation lies.** Not maliciously — release notes drift,
plan names change between minor versions, error messages mislead, and the
Python SDK still hasn't caught up to the v3 API. **Every gotcha we
actually hit is documented in [`skill/lessons-learned.md`](skill/lessons-learned.md)**
with the exact diagnostic command and fix.

**3. Sales SMEs need both technical depth and pitch-perfect positioning.**
The skill keeps them in one place because **technical credibility is what
makes the sales pitch land in an enterprise interview**.

## Highlights from the lessons-learned file

A taste of the gotchas you'll save yourself by reading
[`skill/lessons-learned.md`](skill/lessons-learned.md) first:

- **The IBM Cloud `account.frozen` flag** — JWT-level trial-account gate
  that causes billable ops to silently fail. Read inputs work, writes
  return 500 or just hang. Decode the JWT to detect.
- **Lite plan provisioning syntax** — plan name is `lakehouse-lite` (not
  `lite`); param shape is `{"datacenter":"ibm:us-south:dal","use_case":"ai"}`
  (release notes say `"generative_ai"` — they're wrong).
- **`cpdctl wx-data bucket create` for `ibm_cos`** — must omit `auth_mode`
  and `provider` even though the JSON schema accepts them. Server
  conditional validation isn't in the OpenAPI.
- **catalog_tags can't contain colons** in cpdctl (client-side regex
  `^[A-Za-z0-9 _-]+$`) — but the v3 REST API accepts them. When cpdctl
  rejects, use curl.
- **No SQL execution endpoint exists in watsonx.data v3 REST.** Only
  `query_explain` and `query_explain_analyze`. Run SQL via Spark
  applications, the web console, or direct Presto wire protocol on the
  engine pod.
- **`ibm-watsonxdata` Python SDK is still on v2** (release 0.8.0,
  July 2025) — predates v3 GA. Patch `service_url` to v3 manually.

## Verified against IBM v3 API

The OpenAPI spec at
[`skill/v3-api/watsonxdata-v3.openapi.json`](skill/v3-api/watsonxdata-v3.openapi.json)
is a frozen snapshot from
<https://cloud.ibm.com/apidocs/watsonxdata-v3.json>. Every recipe in
this repo has been validated against the schema, not just against
`cpdctl` (which lags). See [`skill/v3-api/v3-api.md`](skill/v3-api/v3-api.md)
for the canonical curl reference.

Refresh the snapshot monthly:

```bash
curl -fsSL https://cloud.ibm.com/apidocs/watsonxdata-v3.json \
  -o skill/v3-api/watsonxdata-v3.openapi.json
date -u +%Y-%m-%dT%H:%M:%SZ > skill/v3-api/SNAPSHOT_DATE
git diff skill/v3-api/  # spot breaking changes
```

## Reading order

New to this? Read in this order:

1. [`skill/SKILL.md`](skill/SKILL.md) — the 21-doc index + mental model
2. [`skill/sales-enablement/README.md`](skill/sales-enablement/README.md) —
   if you're a sales SME, start here for the 30/60/90 plan
3. [`skill/auth/auth.md`](skill/auth/auth.md) — get logged in
4. [`skill/recipes.md`](skill/recipes.md) — R1 (greenfield) → R3 (RAG) → R5 (Terraform)
5. [`skill/lessons-learned.md`](skill/lessons-learned.md) — before debugging anything weird

For Sales SME interview prep specifically, the high-value sequence is:

1. [`skill/sales-enablement/README.md`](skill/sales-enablement/README.md)
2. [`skill/sales-enablement/01-lakehouse.md`](skill/sales-enablement/01-lakehouse.md)
   through [`04-streaming.md`](skill/sales-enablement/04-streaming.md)
3. [`skill/sales-enablement/cross-portfolio-story.md`](skill/sales-enablement/cross-portfolio-story.md)
4. [`skill/sales-enablement/competitive.md`](skill/sales-enablement/competitive.md)
5. [`skill/sales-enablement/interview-prep.md`](skill/sales-enablement/interview-prep.md)

## Contributing

PRs welcome. If you hit a new IBM CLI gotcha, please add a dated entry
to `skill/lessons-learned.md` with:

- The exact symptom (copy-paste the error)
- The diagnostic command that revealed root cause
- The fix
- A reusable pattern if the lesson generalizes

That's the operating model. See the "Session retrospective" entry in
`skill/lessons-learned.md` for more.

## License

MIT. Use it. Ship it. Win the interview.

---

<sub>Built by [@slysik](https://github.com/slysik). Not affiliated with
IBM; product names are trademarks of their respective owners. The
information here reflects publicly-available IBM documentation, IBM blog
posts, and field-tested experience as of mid-2026 — verify current
product naming + pricing before any commercial commitment.</sub>
