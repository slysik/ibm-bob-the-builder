---
name: watsonx-data-fabric
description: "Build anything in the IBM watsonx / Cloud Pak for Data 'Data Fabric' stack from the CLI: provision watsonx.data lakehouse (Presto/Spark/Milvus, Iceberg catalogs, COS buckets), IBM Knowledge Catalog (catalogs, projects, data assets, glossaries, policies, masking, lineage), DataStage flows, Data Virtualization, Watson Query, Master Data Management / Match 360, watsonx.ai foundation-model deployments, watsonx.governance factsheets, COS buckets, IAM access groups, trusted profiles, service IDs, API keys. USE FOR: ibmcloud login, ibmcloud resource service-instance create, ibmcloud plugin install cloud-pak-for-data / cloud-object-storage / code-engine, cpdctl wx-data engine create, cpdctl wx-data bucket register, cpdctl asset data-asset create, cpdctl project create, cpdctl wx-ai deployment create, cpdctl datastage flow create, Presto/Iceberg/Spark/Milvus on watsonx.data, IKC catalog + glossary + governance rules, watsonx.ai prompt + RAG deploy, watsonx.governance factsheet, design IBM data fabric reference architecture, compare watsonx.data vs Snowflake. DO NOT USE FOR: Snowflake/Cortex (use snowflake-cortex), Azure Foundry, AWS Bedrock."
license: MIT
metadata:
  author: slysik
  version: "0.1.0"
---

# IBM watsonx Data Fabric Skill

Purpose: stand up and operate any component of the IBM **Data Fabric** (the
combined **Cloud Pak for Data + watsonx** stack) from the command line. The
skill is opinionated toward **watsonx as a Service on IBM Cloud** (the
`ibmcloud login --apikey "$IBM_API_KEY" -r us-south` path) but every recipe
also works on Cloud Pak for Data Software (`cpdctl` against a CP4D URL).

## What IBM calls "Data Fabric"

| Capability | IBM product | Primary CLI |
|---|---|---|
| Lakehouse (Iceberg + Presto + Spark + Milvus) | **watsonx.data** | `cpdctl wx-data ...` (+ `ibmcloud resource service-instance`) |
| Catalog, glossary, lineage, masking | **IBM Knowledge Catalog (IKC)** | `cpdctl asset ...`, `cpdctl project ...` |
| ETL / data integration | **DataStage** (on CP4D / as a Service) | `cpdctl datastage ...` |
| Federated query | **Data Virtualization / Watson Query** | `cpdctl connection ...` + SQL |
| Master data / 360-degree view | **Match 360 / MDM** | REST + `cpdctl` |
| Foundation-model platform | **watsonx.ai** | `cpdctl wx-ai ...` |
| AI governance, factsheets | **watsonx.governance** | `cpdctl` + REST |
| Object storage backing lakehouse | **IBM Cloud Object Storage (COS)** | `ibmcloud cos ...` |
| Identity, RBAC | **IBM Cloud IAM** | `ibmcloud iam ...` |
| Container runtime for services/agents | **Code Engine** | `ibmcloud ce ...` |

## When to load which sub-doc

| Sub-doc | Use when |
|---|---|
| [auth/auth.md](auth/auth.md) | First-time setup, switching accounts, service IDs, API keys, `ibmcloud` plugins, `cpdctl` install + profiles, trusted profiles, MFA. |
| [watsonx-data/watsonx-data.md](watsonx-data/watsonx-data.md) | Provision a watsonx.data instance, register COS buckets, create Iceberg/Hive catalogs, provision Presto (Java/C++)/Spark/Milvus engines, run SQL, ingest, submit Spark jobs. |
| [knowledge-catalog/knowledge-catalog.md](knowledge-catalog/knowledge-catalog.md) | Create IKC catalogs and projects, register connections, create data assets, build glossary/categories/terms, attach governance rules, configure masking and row-level rules, browse lineage. |
| [watsonx-ai/watsonx-ai.md](watsonx-ai/watsonx-ai.md) | Deploy foundation models (provided, deploy-on-demand, custom), Prompt Lab + REST `text/generation`, RAG with Milvus, tuning, factsheets. |
| [datastage-dv/datastage-dv.md](datastage-dv/datastage-dv.md) | DataStage flows, Data Virtualization / Watson Query connections, Match 360 / MDM stubs. |
| [recipes.md](recipes.md) | End-to-end recipes: greenfield data fabric in one script, lakehouse + IKC governance + Prompt Lab RAG, dbt-on-Presto, lineage publishing. |
| [lessons-learned.md](lessons-learned.md) | **Read this first when a recipe fails.** Dated log of every gotcha we've actually hit (wrong plan name, secret-vs-name confusion, ADLS-only fields rejected for COS, async polling, CRN vs GUID, frozen-account behavior, etc.) plus reusable patterns (idempotent provisioning, secret hygiene, discover-before-guess). |
| [v3-api/v3-api.md](v3-api/v3-api.md) | **Canonical v3 REST reference**, verified against the official OpenAPI spec snapshot in [`v3-api/watsonxdata-v3.openapi.json`](v3-api/watsonxdata-v3.openapi.json). Use when cpdctl's stricter client-side validation gets in your way, when you need a curl-only path for CI, or when the Python SDK (still v2) is missing an operation. |
| [sales-enablement/README.md](sales-enablement/README.md) | **Data Fabric SME sales enablement** — 4-pillar product expertise (watsonx.data, watsonx.data intelligence, watsonx.data integration, Confluent), competitive battlecards (Databricks, Snowflake, AWS, Informatica, Collibra, Redpanda), IBM value assessment methodology, persona talk tracks (CDO/CFO/CTO/Eng/Architect/LOB), and the cross-portfolio integrated story. Use when prepping for sales calls, value assessments, RFPs, or the IBM Level-3 product certification. |

## Mental model

```
                ┌───────────────── IBM Cloud / Cloud Pak for Data ─────────────────┐
                │                                                                  │
   ibmcloud  ──▶│  IAM (users, service IDs, access groups, trusted profiles)       │
   login        │     │                                                            │
                │     ▼                                                            │
                │  ┌────────────────────────────────────────────────────────────┐  │
                │  │ IBM Knowledge Catalog (IKC) ── governance plane            │  │
                │  │  catalogs · glossary · rules · masking · lineage           │  │
                │  └─────────────┬──────────────────────────┬───────────────────┘  │
                │                │ policies                 │ assets/lineage       │
                │  ┌─────────────▼─────────┐  ┌─────────────▼────────────────────┐ │
                │  │ watsonx.data (lake-   │  │ DataStage / Data Virtualization  │ │
                │  │ house): Presto C++/   │  │ Match 360 / MDM                  │ │
                │  │ Java + Spark + Milvus │  │ (movement, federation, MDM)      │ │
                │  │ on Iceberg in COS     │  └──────────────────────────────────┘ │
                │  └─────────────┬─────────┘                                       │
                │                │ governed SQL / vectors                          │
                │  ┌─────────────▼────────────────────────────────────────────┐    │
                │  │ watsonx.ai  (foundation models, prompt lab, tuning, RAG) │    │
                │  │     + watsonx.governance (factsheets, model risk)        │    │
                │  └──────────────────────────────────────────────────────────┘    │
                └──────────────────────────────────────────────────────────────────┘
```

Read that as: **IKC governs**, **watsonx.data stores + queries**, **DataStage
moves**, **watsonx.ai reasons**, **watsonx.governance audits**. COS is the
underlying object store; IAM is the front door.

## Required environment

```bash
# Required for every recipe in this skill
export IBM_API_KEY=...                       # IBM Cloud user or service-ID API key
export IBM_REGION=us-south                   # us-south, us-east, eu-de, eu-gb, au-syd, ca-tor, jp-tok
export IBM_RESOURCE_GROUP=Default            # or a dedicated rg, e.g. rg-datafabric
export IBM_ACCOUNT_ID=$(ibmcloud account show --output json 2>/dev/null | jq -r .account_id)
# watsonx.data + watsonx.ai use the same IAM identity but separate service CRNs.
export WXD_INSTANCE_NAME=wxd-prod
export WXAI_INSTANCE_NAME=wxai-prod
export COS_INSTANCE_NAME=cos-datafabric
```

## Bootstrapping the CLI (full detail in `auth/auth.md`)

```bash
# 1. Log in (the auth step the user asked for)
ibmcloud login --apikey "$IBM_API_KEY" -r "$IBM_REGION"
ibmcloud target -g "$IBM_RESOURCE_GROUP"

# 2. Plugins for every part of the fabric
ibmcloud plugin install -f cloud-object-storage
ibmcloud plugin install -f cloud-pak-for-data       # provisioning + watsonx services
ibmcloud plugin install -f code-engine              # runtime for FastAPI/agents
ibmcloud plugin install -f kubernetes-service       # if you use IKS/ROKS
ibmcloud plugin install -f schematics               # for Terraform-style automation

# 3. cpdctl (the actual data-fabric CLI: assets, projects, watsonx.data, watsonx.ai)
platform=$(uname -s | tr '[A-Z]' '[a-z]'); arch=$(uname -m | sed 's/x86_64/amd64/')
curl -fsSLO "https://github.com/IBM/cpdctl/releases/latest/download/cpdctl_${platform}_${arch}.tar.gz"
tar -xzf "cpdctl_${platform}_${arch}.tar.gz" && sudo mv cpdctl /usr/local/bin/

# 4. Link cpdctl to your ibmcloud session (no second login needed)
cpdctl config profile set wx --ibmcloud
cpdctl config profile use wx
cpdctl version && cpdctl wx-data --help
```

## Defaults & conventions used in this skill

- **One COS instance per environment** (`cos-<env>`), one **bucket per
  catalog**: `wxd-<env>-<domain>` (e.g. `wxd-prod-finance`). Region-local
  buckets only — never cross-region for the lakehouse.
- **Catalog naming**: `iceberg_<domain>` for Iceberg, `hive_<domain>` for
  Hive-format, `mv_<purpose>` for Milvus vector collections.
- **Engines**: separate `presto_bi` (Java, for governed SQL/BI), `presto_fast`
  (C++, for high-throughput analytics), `spark_etl` (for ingestion + Iceberg
  maintenance), `spark_ai` (for ML/feature workloads). Bills are per-engine,
  so isolate.
- **Projects vs catalogs vs spaces** (IKC/watsonx):
  - **Catalog** = governed, shared, asset-level access control.
  - **Project** = workbench (notebooks, jobs, flows, models) for a team.
  - **Space** = deployment target for ML/AI assets.
- **Governance first**: register every connection in IKC before pointing
  watsonx.data or DataStage at it. That is what makes lineage and masking
  flow end-to-end — the JD-style "data fabric" promise.
- **Wrap every Cortex-equivalent (watsonx.ai) call in a deployment** so
  prompts, models, and guardrails live in source control, not ad-hoc HTTP.

## 60-second smoke test (after auth)

```bash
ibmcloud resource service-instances --service-name lakehouse  # watsonx.data
ibmcloud resource service-instances --service-name pm-20      # watsonx.ai (Watson ML)
ibmcloud resource service-instances --service-name cloud-object-storage
cpdctl project list
cpdctl wx-data engine list   # requires WX_DATA_INSTANCE_ID set
cpdctl wx-ai deployment list
```

If any of those fail, jump to `auth/auth.md` → "Troubleshooting".

## Quick recipes (load full sub-doc for details)

```bash
# (1) Provision a watsonx.data Lite instance and capture its ID
ibmcloud resource service-instance-create "$WXD_INSTANCE_NAME" \
  lakehouse lite "$IBM_REGION" \
  -p '{"use_case":"generative_ai"}'
export WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance \
  "$WXD_INSTANCE_NAME" --output json | jq -r '.[0].guid')

# (2) Register an existing COS bucket as an Iceberg catalog
cpdctl wx-data bucket register \
  --bucket-name wxd-prod-finance \
  --bucket-type ibm_cos \
  --endpoint "s3.us-south.cloud-object-storage.appdomain.cloud" \
  --access-key "$COS_HMAC_AK" --secret-key "$COS_HMAC_SK" \
  --catalog-name iceberg_finance --catalog-type iceberg

# (3) Provision a Presto (Java) engine and associate the catalog
cpdctl wx-data engine create --engine-name presto_bi \
  --engine-type presto --engine-version 0.294 --engine-size small
cpdctl wx-data catalog associate \
  --catalog-name iceberg_finance --engine-name presto_bi

# (4) Create an IKC project, register a connection, create a data asset
cpdctl project create --name fin-analytics --output json \
  --storage '{"type":"assetfiles","guid":"'"$(uuidgen)"'"}'
# then: cpdctl asset data-asset create  (see knowledge-catalog/knowledge-catalog.md)

# (5) Deploy a watsonx.ai foundation model and call it
cpdctl wx-ai deployment create --name granite-13b-prod \
  --asset-id <foundation_model_asset_id> \
  --space-id "$WX_SPACE_ID" \
  --hardware-spec-name S
```

## Cross-skill notes

- For Snowflake parallels (Cortex Search ≈ watsonx.data + Milvus, Cortex
  Analyst ≈ watsonx.ai text-to-SQL on a semantic layer), see the
  `snowflake-cortex` skill.
- For browser-driven UI verification of provisioned consoles, see `bowser`.
# Data Fabric SME — Sales Enablement

Purpose: get to **Level-3 minimum product expertise** across the four pillars
in the IBM Product Sales SME (Data Platform) JD, with conversational fluency
on differentiators, competitive landscape, discovery, objection handling,
and value articulation.

Target persona answering this skill: an enterprise Product Sales SME owning
a Southeast US territory (NC, SC, KY, TN, GA, AL), accountable for revenue
across the **watsonx.data portfolio + Confluent**.

## The 4 pillars (and the JD's exact language)

| # | Pillar | IBM offering | What "winning" looks like |
|---|---|---|---|
| 1 | **Data Lakehouse** | **watsonx.data** | Open hybrid lakehouse on Apache Iceberg, Presto + Spark + Milvus, replaces / lands alongside Databricks & Snowflake |
| 2 | **Data Intelligence** | **watsonx.data intelligence** (formerly IBM Knowledge Catalog + Manta + Data Product Hub) | Governance, lineage, quality, data products — Leader in 3 Gartner MQs (2025/26) |
| 3 | **Data Integration** | **watsonx.data integration** (unifies DataStage + StreamSets + Databand + Data Replication + Unstructured Data Integration) | One control plane for batch, streaming, CDC, observability, AI-pipeline assistant on Granite 3.1 |
| 4 | **Real-Time Streaming** | **Confluent + watsonx.data** (Confluent is now an IBM product — acquisition completed March 2026) | Confluent Tableflow → Iceberg → governed zero-copy query via watsonx.data |

## Read order

| Sub-doc | Purpose |
|---|---|
| [01-lakehouse.md](01-lakehouse.md) | watsonx.data: pitch, differentiators, competitive (Databricks/Snowflake/AWS), discovery, objections, demo. |
| [02-intelligence.md](02-intelligence.md) | watsonx.data intelligence: governance + lineage + data products. Competitive vs Collibra, Informatica EDC, Alation. |
| [03-integration.md](03-integration.md) | watsonx.data integration: batch + stream + CDC + observability + unstructured. Competitive vs Informatica IICS, Fivetran, dbt, Matillion. |
| [04-streaming.md](04-streaming.md) | Confluent + watsonx.data + IBM MQ + IBM Z. Competitive vs MSK/Kinesis, Redpanda, Azure Event Hubs. |
| [competitive.md](competitive.md) | Side-by-side battlecards for every named competitor in the JD. |
| [value-assessment.md](value-assessment.md) | IBM Value Assessment methodology + per-pillar ROI frameworks. |
| [personas.md](personas.md) | CDO / CFO / CTO / Data Engineer / Data Architect talk tracks. |
| [cross-portfolio-story.md](cross-portfolio-story.md) | The single integrated narrative that lets you sell all four together. |
| [interview-prep.md](interview-prep.md) | **For the actual interview.** STAR-story templates for all 8 common questions, drilled answers to the most-likely product/sales/behavioral questions, questions to ask them, anti-patterns, and a 90-min interview-flow playbook. |
| [southeast-territory.md](southeast-territory.md) | Territory plan + named top-30 Fortune 1000 HQs in NC/SC/KY/TN/GA/AL, industry-play matrix, account research checklist, and travel/cadence logistics. |
| [certifications.md](certifications.md) | The exact path to Level-3 expertise in 90 days — IBM Sales Foundation → Sales Mastery → Technical Sales Mastery + adjacent cloud/Confluent/industry certs. |

## 30 / 60 / 90 day Level-3 plan

The JD requires "Achieve and maintain Level 3 minimum product expertise."
Here's the path.

### Days 1–30 — foundation

| Week | Outcome | Activity |
|---|---|---|
| 1 | Product fluency baseline | Read all 8 sub-docs in this skill. Watch the 4 IBM "What is…" overview videos (linked at bottom of each pillar doc). Provision a watsonx.data Lite + watsonx.data intelligence trial (free 30 days, walks through console). |
| 2 | Hands-on the lakehouse | Run recipe R1 from `../recipes.md` (provision wxd-dev + Iceberg catalog), R2 (CSV → Iceberg via Spark), R3 (RAG over Iceberg + Milvus). |
| 3 | Hands-on the intelligence + integration | Create a project in watsonx.data intelligence, run automated metadata enrichment + generate business terms with the AI agent. Build one DataStage flow + one StreamSets flow. |
| 4 | Hands-on Confluent | Stand up a free Confluent Cloud cluster, enable Tableflow on one topic, query it from watsonx.data Presto via federation. Capture screenshots — you'll reuse them in demos. |

### Days 31–60 — competitive + value

| Week | Outcome | Activity |
|---|---|---|
| 5 | Competitive depth | Read `competitive.md` cover to cover. For each named competitor (Databricks, Snowflake, AWS, Informatica, Collibra, Redpanda), write 3 "why we win" + 3 "where they win" bullets in your own words. |
| 6 | Value articulation | Complete the IBM Value Realization workshop (internal: VRA / Promontory). Practice the watsonx.data 50% cost-reduction claim and back it with the Forrester TEI study. |
| 7 | Discovery practice | Run 5 mock discovery calls with peers, using the discovery questions in each pillar doc. Record yourself; review. |
| 8 | Demo proficiency | Build a 15-minute end-to-end demo that touches all 4 pillars: ingest with watsonx.data integration → govern with intelligence → store in lakehouse → stream events via Confluent. Use the script in `cross-portfolio-story.md`. |

### Days 61–90 — go-to-market

| Week | Outcome | Activity |
|---|---|---|
| 9 | Territory plan | Build your Southeast territory plan: top-20 accounts, install-base map (existing IBM customers, Confluent customers, Databricks/Snowflake competitive displacement targets), 90-day pipeline goal. |
| 10 | Value assessments live | Co-deliver 2 value assessments with the Americas VA team using `value-assessment.md` templates. |
| 11 | Sales play execution | Run all 4 Americas sales plays in territory: Data Lakehouse, Data Intelligence, Data Integration, Real-Time Streaming. |
| 12 | Certification | Pass the IBM Sales Mastery exam for Data Platform (Level 3) and post results in Slack #datafabric-sme. |

## Certifications & external proof points to cite in calls

- **Gartner Magic Quadrant Leader**: 2026 Augmented Data Quality, 2025 Metadata Management, 2025 Data & Analytics Governance Platforms — all three earned by **watsonx.data intelligence**.
- **Forrester TEI study** on watsonx.data: 459% ROI, 50% TCO reduction vs traditional warehouse pattern (cite the report, don't paraphrase).
- **IDC**: 83% of orgs revamped data strategy in response to gen AI (used to anchor the "AI-ready data" theme).
- **51% of organizations** report negative impact from IT skills shortage (used to position the AI-powered pipeline assistant in watsonx.data integration).
- **87% of organizations** rely on 3+ integration tools today (used to position the unified watsonx.data integration control plane).
- **80% of companies** rely on stale data for decision-making (used in the Confluent + watsonx.data joint pitch).

## Operating principles for this role

1. **Sell the portfolio, not the SKU.** The JD names "cross-portfolio: how all four products work together" as a required competency. Every value assessment should touch at least 2 pillars; ideally 3.
2. **Lead with the business outcome, not the architecture.** The JD lists four named outcomes: cost optimization, AI readiness, regulatory compliance, time-to-insight. Map every conversation to one of those.
3. **Bring the Value Assessment to every pilot.** The JD explicitly: "Ensure operational rigor so that a value assessment is part of all pilots and hands-on technology engagements."
4. **Know the install base.** Where Confluent or DataStage or Db2 is already in the account, lead with the upgrade/migration motion. Greenfield is harder and slower.
5. **Open lakehouse, hybrid deployment, governed data products, real-time streaming, AI-powered data engineering** — these are the 5 IBM-vs-everyone differentiators the JD calls out by name. Memorize them; lead with them.

## Maintenance

Refresh quarterly. IBM data-platform product naming and acquisition moves faster than the docs do. If you spot a discrepancy, log it in `../lessons-learned.md` so the next person to load this skill doesn't repeat your investigation.
# Pillar 1 — Data Lakehouse: watsonx.data

## 60-second elevator pitch

> "watsonx.data is IBM's open hybrid data lakehouse. It runs on Apache
> Iceberg, lets you query the same data with multiple engines (Presto,
> Spark, prestissimo, Milvus for vectors) without copying or moving it,
> and deploys on IBM Cloud, AWS, or in your data center on Red Hat
> OpenShift. Customers cut warehouse costs by up to 50% by moving cold
> and warm workloads off Snowflake or Db2 Warehouse onto Iceberg in
> object storage, while keeping the hot BI workloads where they are.
> And because the same Iceberg tables are queryable from Confluent
> Tableflow, watsonx.ai, and any other Iceberg-aware engine, you get an
> AI-ready foundation without a re-platforming project."

## What you must know cold

### The architecture in one diagram

```
                    BI tools / dbt / Notebooks / watsonx.ai
                                    │
                  ┌─────────────────┴────────────────────┐
                  │  Presto (Java) · Presto (C++)         │   ← multi-engine
                  │  Spark · Milvus · prestissimo         │
                  └─────────────────┬────────────────────┘
                                    │
                  ┌─────────────────┴─────────────────────┐
                  │  Metadata Service (MDS)               │   ← Iceberg REST
                  │  Iceberg REST API + Unity Catalog API │     + Unity APIs
                  └─────────────────┬─────────────────────┘
                                    │
                  ┌─────────────────┴─────────────────────┐
                  │  Apache Iceberg tables                │   ← open format
                  │  on COS / S3 / ADLS / GCS / on-prem   │
                  └───────────────────────────────────────┘
```

### Key facts to drop in calls

- **Open table format**: Apache Iceberg (the same format Snowflake, Databricks,
  and AWS now all support). MDS speaks the Iceberg REST Catalog API and the
  Unity Catalog Open API — so any engine that speaks either spec can read
  your tables.
- **Multi-engine, single copy**: Presto for federated SQL, Spark for ETL +
  ML, Milvus for vectors (RAG), all on the same Iceberg tables. No copy.
- **Hybrid deployment**: SaaS on IBM Cloud, SaaS on AWS, customer-owned on
  Red Hat OpenShift, even a developer edition that fits on a laptop. Same
  metadata model across all four.
- **Governed**: integrates with **watsonx.data intelligence** (IKC) via the
  Common Policy Gateway (CPG). Column masking, row-level filtering, and
  data classification policies are enforced *inside the Presto engine* —
  not bolted on at the BI layer.
- **AI-ready**: Milvus is integrated as a service (not a separate buy);
  vector + SQL + keyword hybrid search in one workspace; embedding
  models from watsonx.ai run alongside the data.

### Editions & pricing (territorial relevance)

- **Lite** (free, 500 RU / 30 days) — for trials and POCs.
- **Enterprise** — Resource Unit (RU) based hourly billing, scaled by
  engine size + count. Account-scoped metadata is automatic on new instances.
- **Software (on-prem)** — Red Hat OpenShift; sold via IBM Software Hub.
- **Developer Edition** — single-VM POC, free, useful for SE hands-on.

> RU = roughly 1 vCPU·hour of engine compute. A Lite "small Presto" is
> ~0.5 RU/hr; Enterprise scales from XS to XL with autoscaling.

## The 7 IBM-only differentiators (memorize)

These are the moves no competitor has all of:

1. **Open lakehouse architecture (not vendor-locked Iceberg).** MDS speaks
   both the Iceberg REST AND Unity Catalog APIs. Databricks-Iceberg is
   Iceberg behind a proprietary Unity catalog; Snowflake-Iceberg is
   Iceberg behind a Snowflake catalog. Only watsonx.data exposes both
   open standards simultaneously.
2. **Multiple query engines on the same data** with workload-appropriate
   billing. Presto for federated SQL, Presto (C++) for high-throughput
   analytics with Query Optimizer, Spark for ETL + ML, Milvus for RAG.
   Customers spin up the right engine for the right workload at the right
   cost.
3. **Hybrid deployment** — same product runs SaaS or on-prem with
   identical APIs. Critical for regulated industries (financial services,
   healthcare, public sector — three of the JD's named target verticals).
4. **Built-in vector DB (Milvus) integrated as a first-class service.**
   No "and you'll also need Pinecone / Chroma / Weaviate." Customers
   building RAG over governed data have one less procurement.
5. **Federation across 30+ sources via Presto** (Db2, Netezza, Snowflake,
   Oracle, Postgres, MySQL, MongoDB, Kafka, S3, ADLS, GCS, Salesforce,
   Teradata, SAP HANA, …). Reduces ETL needs.
6. **Governance integration with watsonx.data intelligence** is in-engine
   (via CPG / Apache Ranger), not bolt-on. Column masks fire inside Presto;
   query results are filtered before they leave the engine.
7. **Confluent now an IBM product** (acquisition completed March 2026).
   Confluent Tableflow → Iceberg → watsonx.data delivers governed
   zero-copy access to streaming data. The competition cannot match the
   full streaming + governed lakehouse + AI stack from a single vendor.

## Competitive lightning round

Full battlecards are in `competitive.md`. Two-liners for fast calls:

| Competitor | Where they win | Where we win |
|---|---|---|
| **Databricks** | Spark-native customer base, Mosaic ML, native notebooks UX | Iceberg-first (not Unity-locked); Presto SQL for BI; hybrid deploy; cheaper for "warm" data; governed data products without buying Unity Catalog |
| **Snowflake** | Single-pane SaaS UX, perf on hot data, BI tool ecosystem | Open Iceberg (no re-ingest), 50%+ cheaper for warm/cold data, hybrid deploy, federation without copying |
| **AWS (Redshift + Glue + Athena + S3 + Bedrock)** | Native AWS workload, deep AWS service integration | Multi-cloud + on-prem same product; governance/lineage built-in (Glue catalog is metadata-only); single integrated UX vs 6 separate AWS services |
| **Google BigQuery / BigLake** | Easy SQL UX, generous free tier, gen AI tie-in (Gemini) | Multi-cloud; deeper governance; Iceberg-native (BigLake is Google's flavor); customers can keep data on-prem |
| **Cloudera CDP** | On-prem heritage, Hadoop install base | Cloud-native; Iceberg + Milvus + watsonx.ai integration; gen AI story (Cloudera lacks comparable AI-native stack) |
| **Dremio** | Open lakehouse pure-play, lightweight | IBM scale, governance plane, integrated ETL & streaming, Confluent ownership |

## Discovery questions (use 5–7 in a first call)

1. "How many copies of your most important fact tables exist in your environment today — across warehouse, lake, and downstream marts?"
   (Sets up the cost / Iceberg single-copy narrative.)
2. "What percent of your warehouse spend is on data that's read once a quarter or less?"
   (Sets up the warm/cold tiering pitch — that's the 50% savings.)
3. "Where are you on your AI / RAG roadmap, and what's the data source-of-truth your AI agents will pull from?"
   (Sets up Milvus + governance.)
4. "If a regulator asked tomorrow which AI model trained on which exact dataset under which policy, how long would that take to answer?"
   (Sets up watsonx.data intelligence lineage + Manta integration.)
5. "Do you have customers / employees / patients / accounts across multiple lines of business that you'd want a single 360 view of, but each LOB owns its own warehouse?"
   (Sets up the federation + data-product story.)
6. "Are you running on Snowflake, Databricks, or Redshift, and is that contract up for renewal in the next 18 months?"
   (Direct displacement opportunity.)
7. "How much real-time data flows through your business today — events, transactions, sensor feeds — and how much of that lands in your analytics environment within minutes?"
   (Sets up Confluent + Tableflow → watsonx.data.)

## Objections + responses

| Objection | Response |
|---|---|
| "We already have Snowflake / Databricks." | "Great — keep what works. watsonx.data lands alongside via Iceberg. Move the cold and warm tiers, leave the hot BI workload in Snowflake until renewal. We'll show you the bill impact in a 4-week assessment." |
| "Why would I pick IBM for a lakehouse over the cloud-native option?" | "Three reasons: (1) Iceberg is now table-format-as-commodity — Snowflake, Databricks, AWS all support it. The question isn't *table format*, it's *governance, hybrid deploy, and AI readiness*, all three of which IBM does end-to-end with one vendor. (2) Forrester measured 459% ROI / 50% TCO reduction in the customer they studied. (3) IBM owns Confluent now — nobody else has the streaming + lakehouse + AI stack." |
| "Iceberg is open, why do I need IBM specifically?" | "Iceberg is the table format. The value is in the *catalog* (MDS speaks both Iceberg REST AND Unity APIs — most vendors lock you to one), the *engines* (we ship 4: Presto Java, Presto C++, Spark, Milvus), the *governance* (in-engine column masking via CPG), and the *AI integration* (watsonx.ai, Milvus, vector search). You can pull Iceberg files out of watsonx.data at any time — zero lock-in." |
| "We're an AWS / Azure / GCP shop, you're IBM Cloud." | "watsonx.data runs on AWS today (Mumbai, expanding); on Azure roadmap; and on-prem on OpenShift. Your data lives where you choose. Hybrid is our differentiator, not a limitation." |
| "Performance vs Snowflake on big queries?" | "Presto (C++) with Query Optimizer is competitive within 10–15% on equivalent hardware for TPC-DS-style workloads, and *cheaper* for federated queries because you don't pay to land data in Snowflake first. Bring us a representative query; we'll benchmark." |
| "Lite plan didn't work for me in a trial / Spark engine is finicky." | "Lite intentionally caps compute to prevent abuse — it's not representative of Enterprise. Let's stand up a 30-day Enterprise POC against your actual data; that's the real test." |

## Demo flow (15 minutes, repeatable in any first call)

1. **(2 min) Open the watsonx.data console.** Show the Infrastructure
   page: 4 engine types, 5+ data sources, sample GoSales catalog. Point
   out "one console, four engines."
2. **(3 min) Run a federated SELECT** that joins an Iceberg table with a
   live Postgres view via Presto. "Notice we never moved the Postgres
   data — Presto did the join in-engine."
3. **(3 min) Switch to a Spark notebook,** run `spark.sql(...)` against
   the same Iceberg table. "Same data, different engine, different
   workload. We chose the right tool, not duplicated the data."
4. **(3 min) Open watsonx.data intelligence, show a column-masking
   policy** on `customer_email`. Re-run the Presto query as a different
   user — email is masked. "Governance lives in the engine, not a BI
   layer that can be bypassed."
5. **(2 min) Show Milvus** querying vector embeddings of policy
   documents alongside the same Iceberg table — RAG with governed data.
6. **(2 min) Open Confluent Cloud,** show a topic with Tableflow
   enabled, point out it now appears as an Iceberg table in watsonx.data
   for zero-copy federated query.

If you have only 5 minutes, do steps 1, 2, 4. If you have 30 minutes,
add an actual ingestion via DataStage flow + a policy authored live in
watsonx.data intelligence.

## Business outcomes (the four named in the JD, with proof points)

| Outcome | Quantified claim | How watsonx.data delivers it |
|---|---|---|
| **Cost optimization** | 50% TCO reduction (Forrester TEI) | Move warm/cold tier from warehouse to Iceberg on COS/S3; pay engine compute only when querying. |
| **AI readiness** | Time-to-RAG from 6 months → 6 weeks (IBM customer testimonials) | Milvus + Iceberg + watsonx.ai in one platform; no procurement of separate vector DB or pipeline tool. |
| **Regulatory compliance** | Audit trail from data source → AI model in minutes | watsonx.data intelligence lineage + in-engine column masking + factsheets in watsonx.governance. |
| **Time-to-insight** | "Days, not months" for new data sources | Presto federation reads remote sources without ETL; Iceberg time-travel for instant point-in-time queries. |

## Sales play (Americas: "Data Lakehouse")

Standard motion this quarter:

1. **Identify**: account has Snowflake / Databricks / Redshift contract
   renewal in next 18 months, or active gen-AI initiative without a data
   foundation, or running on-prem CDP / Hadoop.
2. **Open**: deliver the lakehouse value assessment (4-week engagement,
   typically free for qualified accounts). Output is a TCO model + a
   prioritized workload migration plan.
3. **Pilot**: 30-day watsonx.data Enterprise POC on 1–2 high-value
   workloads. Concrete success criteria — TCO delta, query
   perf parity, governance enforcement demo.
4. **Land**: 12-month commitment with a multi-engine pricing structure
   that lets the customer ramp at their own pace.
5. **Expand**: bring in watsonx.data intelligence (next quarter),
   then watsonx.data integration, then Confluent — that's the full
   portfolio.

## Where to go deep

- IBM docs: <https://www.ibm.com/products/watsonx-data>
- Forrester TEI report on watsonx.data: ask Marketing for current link
- Hands-on: `../recipes.md` R1–R3
- API depth: `../v3-api/v3-api.md`
- Common gotchas: `../lessons-learned.md` (Lite plan limitations, frozen
  accounts, etc. — knowing these makes you credible in calls)
- Competitive depth: `competitive.md` §1 (Databricks, Snowflake, AWS)
# Pillar 2 — Data Intelligence: watsonx.data intelligence

## What it is (and what it was)

**watsonx.data intelligence** (launched May 2025) is the rebrand and
unification of:

- **IBM Knowledge Catalog (IKC)** — data governance, glossary, classification
- **Manta** (acquired Dec 2023) — column-level data lineage
- **Data Product Hub** — discovery + delivery of governed data products
- **Data Quality** — profiling, rules, automated checks
- **Knowledge Accelerators** — predefined business terms / glossaries for
  fast onboarding (Finance, Healthcare, etc.)
- **Data Intelligence Agent** (Sept 2025) — gen-AI assistant for metadata
  enrichment, glossary generation, natural-language search

It is the **governance plane** for the data fabric. Nothing else in the
portfolio (watsonx.data, watsonx.data integration, Confluent) gets policy
enforcement, lineage, or data-product packaging without it.

## 60-second elevator pitch

> "watsonx.data intelligence is IBM's data governance, lineage, quality,
> and data-products platform — and a Leader in three Gartner Magic
> Quadrants: Augmented Data Quality 2026, Metadata Management 2025, and
> Data & Analytics Governance 2025. The story now is **context for AI**:
> your AI agents and your humans both fail when data lacks context — the
> meaning, lineage, quality, and governance that make it usable.
> watsonx.data intelligence creates that context at scale, with gen-AI
> agents that auto-generate business glossaries 100× faster, auto-classify
> sensitive data, and trace end-to-end AI lineage from source data → model
> → policy → output."

## Key facts to drop in calls

- **Three Gartner Magic Quadrant Leader positions** — cite by name and year
  when objections come up around "Collibra is the leader." (As of 2025/26,
  IBM is *also* a Leader; not a challenger.)
- **Productivity numbers IBM publishes**:
  - **110% productivity boost** for data stewards
  - **90% time saved** for data engineers
  - **95% time savings** for data consumers (self-service discovery)
  - Source: IBM publishes these on the watsonx.data intelligence product
    page; treat as marketing claims to validate with prospect data
    during the value assessment.
- **Knowledge Accelerators** ship pre-built term catalogs for 6+ industries
  (banking, insurance, healthcare, retail, supply chain, customer 360).
  Critical for industries with regulatory pressure — saves 6+ months of
  taxonomy work.
- **OpenLineage native producer**: watsonx.data and watsonx.data integration
  emit OpenLineage events automatically. Manta consumes them. This is the
  open-standard lineage story that wins vs Collibra (proprietary) and
  Informatica EDC (heavy import process).
- **End-to-end AI lineage** — traces which model trained on which dataset
  under which policy. Critical for EU AI Act / NIST AI RMF compliance.
- **Data Product Hub** — package an Iceberg table + glossary + policies +
  quality rules as a published "data product" with SLA + ownership;
  consumers subscribe via watsonx.data zero-copy delivery.

## The 4 sub-pillars (memorize the names — they're how IBM markets it)

| Sub-pillar | What it does | Differentiator |
|---|---|---|
| **Data Governance & Catalog** | Glossary, classifications, policies, access rules enforced at runtime via the Common Policy Gateway | Gen-AI glossary generation (100× faster), in-engine masking (CPG), Knowledge Accelerators for fast industry onboarding |
| **Data Quality** | Auto-profile, generate rules, validate continuously | Augmented Data Quality MQ Leader (2026); AI-generated quality rules from business terms; explain rules in plain English |
| **Data Lineage** | Source → transform → consumer + AI lineage (model + policy + output) | Manta acquisition; OpenLineage native producer; column-level lineage across 30+ technologies including SAP, Talend, Informatica PowerCenter, SAS, Databricks, Snowflake |
| **Data Products** | Package + publish + subscribe to governed datasets | Built-in zero-copy delivery to watsonx.data; data-product marketplace UX; Text2SQL for self-service consumers |

## The 6 IBM-only differentiators (memorize)

1. **Three Gartner MQ Leader positions** (Aug Data Quality, Metadata Mgmt,
   Governance). Collibra leads in Governance only; Informatica EDC leads
   in Metadata Mgmt only. **IBM is the only vendor leading all three.**
2. **Gen-AI built in, not bolted on.** The Data Intelligence Agent
   auto-generates business terms, infers classifications, explains rules
   in English, and answers natural-language questions about the catalog.
   Built on watsonx.ai (Granite models) so it inherits enterprise
   governance.
3. **Open lineage standard (OpenLineage)** — watsonx.data, watsonx.data
   integration, and 3rd-party tools emit events natively. Collibra's
   lineage is proprietary import; Informatica's is heavy.
4. **In-engine policy enforcement via CPG.** Column masking and row
   filters fire *inside* Presto / Spark — not at a BI layer that can be
   bypassed. CPG also supports Apache Ranger, Collibra (downloadable
   connector). Open by design.
5. **Knowledge Accelerators** — packaged industry taxonomies that other
   vendors charge separately for or don't offer at all.
6. **Hybrid deployment** — same product on IBM Cloud, AWS, and on-prem
   (Cloud Pak for Data Software). Collibra is SaaS-only.

## Competitive lightning round

| Competitor | Where they win | Where we win |
|---|---|---|
| **Collibra** | Governance UX, enterprise sales motion, ecosystem | 3 MQs vs their 1; OpenLineage native; in-engine masking; gen-AI agent; hybrid deploy; lineage from Manta vs partner integration |
| **Informatica (IDMC / EDC)** | Heritage in data quality, broad connector ecosystem, install base | 3 MQs vs their 2; modern UX; gen-AI agent; OpenLineage; data products marketplace; tighter integration to watsonx.data + watsonx.ai |
| **Alation** | Strong catalog UX, behavioral analytics | 3 MQs vs their 0; built-in lineage (they partner for it); gen-AI native; hybrid deploy; in-engine policy enforcement |
| **Atlan** | Modern UI, "data product" branding | IBM scale + enterprise references; 3 MQs; Manta lineage; in-engine policy enforcement; AI lineage |
| **Microsoft Purview** | Bundled in Azure, free tier | 3 MQs vs their 0; multi-cloud (Purview is Azure-anchored); deeper lineage; data products |
| **OpenMetadata / DataHub (open source)** | Free, modern UX, community | Enterprise support; AI features; AI lineage; in-engine policy; trained / certified staff |

## Discovery questions

1. "When a regulator asks 'which AI model trained on which dataset under which policy', how long does that answer take today?"
2. "Who in your organization owns the business glossary, and is it current? When was it last refreshed?"
3. "What percent of your data assets have an assigned business owner, classification, and data quality SLA?"
4. "How do data consumers find and request access to a new dataset today? Is it self-service or a ticket?"
5. "Are you running Collibra, Informatica, Alation, or an open-source catalog today? When does the contract come up?"
6. "How are you handling EU AI Act / NIST AI RMF / state privacy law compliance for your AI/ML workloads?"
7. "What's your single biggest data-quality incident from the last quarter, and how was the root cause identified?"

## Objections + responses

| Objection | Response |
|---|---|
| "Collibra is the recognized leader." | "True for Governance — they lead that MQ. IBM leads three: Augmented Data Quality 2026, Metadata Management 2025, and Data & Analytics Governance 2025. We're the only Leader across all three categories. Plus our gen-AI glossary generation is now a category Collibra doesn't have." |
| "We already use Informatica." | "Many of our customers do. We integrate — Informatica PowerCenter and Talend metadata flow into watsonx.data intelligence's lineage graph natively. The displacement happens when you start adding data products + AI lineage, which Informatica doesn't have natively." |
| "Why do we need a catalog if we already have an Iceberg lakehouse?" | "Iceberg gives you tables. A catalog gives you *meaning*: who owns this, what does it mean to the business, what's the quality score, what policy applies, who's downstream, who's allowed to see what. Without that, your AI agents are guessing." |
| "Gen-AI glossary generation sounds scary — can I trust it?" | "Every gen-AI suggestion is reviewable + approvable by the data steward before publishing. The model runs on Granite (governed by watsonx.ai) — your data doesn't leave your tenant. Customers using it report 100× speedup on a workflow that previously took 12 months for an enterprise glossary." |
| "We tried IKC before and it was slow." | "Fair. The product is no longer IKC — it's been reworked under the watsonx.data intelligence brand with Manta-based lineage, gen-AI assistants, and modern UX. It's worth a fresh look. Let's run a 30-day trial against your top 5 data assets." |
| "We don't have AI workloads yet, why care about AI lineage?" | "You will. IDC says 83% of orgs have already revamped their data strategy for gen AI. The orgs that *don't* have AI lineage by Q4 will fail their first AI audit. Better to wire it in now than retrofit later." |

## Demo flow (15 minutes)

1. **(3 min) Show the catalog landing page.** Search for a real-looking
   asset (e.g., `customers`). Show classifications, business terms,
   quality score, owner, lineage preview.
2. **(3 min) Run the Data Intelligence Agent.** Ask in natural language:
   "Show me all customer assets with PII that lack a data steward."
   Demonstrate the AI-generated answer.
3. **(3 min) Generate a business glossary** for a new dataset with the
   gen-AI glossary tool. Show the suggestions, approve a few.
4. **(2 min) Open a lineage graph.** Click through from a Tableau
   dashboard upstream to source Db2 + Snowflake + Salesforce. Highlight
   column-level lineage from Manta.
5. **(2 min) Show a Data Product** with attached glossary, quality rules,
   SLA, and a "Deliver to watsonx.data" subscribe button.
6. **(2 min) Switch to watsonx.data Presto** and run a query as a
   non-privileged user — show the column-masking rule firing in-engine.

## Business outcomes (with proof)

| Outcome | Proof point | Quantified claim |
|---|---|---|
| **AI readiness** | Gartner MQ for Aug Data Quality 2026 | 110% steward productivity, time-to-AI cut by 50%+ |
| **Regulatory compliance** | EU AI Act / NIST AI RMF / HIPAA / GDPR support | Audit trail in minutes vs days/weeks |
| **Cost optimization** | Steward + engineer + consumer productivity | $1M+ annual savings on a mid-enterprise data team (validate in VA) |
| **Time-to-insight** | Self-service data products | 95% time savings for consumers (IBM claim) |

## Sales play (Americas: "Data Intelligence")

1. **Trigger**: Collibra / Informatica / Alation contract up in 18 mo,
   active gen-AI initiative, recent regulatory finding, data-quality
   incident in the news, M&A integration challenge.
2. **Open**: 4-week value assessment — quantify lineage gaps, quality
   issues, steward toil, regulatory exposure.
3. **Pilot**: 30-day trial on one business domain (Customer 360 is the
   most common). Build a glossary + lineage + 1 data product end-to-end.
4. **Land**: Per-user tiered subscription + Knowledge Accelerator bundle
   for the customer's primary industry.
5. **Expand**: layer in watsonx.data (the storage governed by IKC),
   watsonx.data integration (the pipelines feeding IKC), watsonx.ai
   (the models governed by AI lineage).

## Where to go deep

- IBM product page: <https://www.ibm.com/products/watsonx-data-intelligence>
- Knowledge Accelerators: <https://www.ibm.com/products/knowledge-accelerators>
- Manta integration deep-dive: ask SE for the OpenLineage architecture deck
- Hands-on: log in to the watsonx.data intelligence trial; create a
  project, import a CSV, run metadata enrichment, generate business terms
- Competitive depth: `competitive.md` §2 (Collibra, Informatica, Alation)
# Pillar 3 — Data Integration: watsonx.data integration

## What it is (the unification story)

**watsonx.data integration** (launched June 2025) is the unified rebrand
of IBM's integration portfolio under one control plane:

| Pre-2025 product | What it does | Now part of watsonx.data integration as… |
|---|---|---|
| **IBM DataStage** | Batch / ETL / ELT pipelines (acquired in the 1990s, the gold standard for enterprise ETL) | "Transform batch data" (DataStage flows) |
| **StreamSets** (acquired 2021) | Real-time streaming flows, low-code | "Stream real-time data" (StreamSets flows) |
| **Data Replication** | CDC / log-based replication (Db2, Oracle, Postgres → targets) | "Replicate data" (Data Replication pipelines) |
| **Databand** (acquired 2022) | Data observability (pipeline failures, anomalies, SLAs) | "Observe data" (Data Observability) |
| **Unstructured Data Integration** (2025-native) | PDFs / docs → entities, classifications, vector embeddings | "Prepare unstructured data" (UDI flows) |

All five are now **one control plane** with shared connections, lineage
emission to watsonx.data intelligence, and a single AI pipeline assistant.

## 60-second elevator pitch

> "watsonx.data integration is the unified control plane for *every*
> data-integration style — batch ETL, real-time streaming, CDC
> replication, observability, and now unstructured data — under one UI,
> one connection library, and one AI assistant. 87% of organizations
> already run 3+ integration tools today, and 51% report skills-shortage
> impact. We solve both: one tool replaces the stack, and a Granite-3.1-
> powered AI pipeline assistant lets a business analyst build a pipeline
> in natural language. Plus DataStage and StreamSets are now both
> available as fully managed SaaS on IBM Cloud and AWS, with hybrid
> execution — design in the cloud, run wherever your data lives."

## Key facts to drop in calls

- **Five integration styles, one control plane**: batch (DataStage),
  streaming (StreamSets), replication (CDC), observability (Databand),
  unstructured (UDI).
- **AI Pipeline Assistant**: GA in DataStage, based on **Granite 3.1 +
  watsonx Assistant**. Describe what you want in English; it generates
  the pipeline. Expansion to StreamSets, CDC, UDI on roadmap.
- **Hybrid execution**: design once on AWS or IBM Cloud, execute pipelines
  on-prem, in another cloud, or in the SaaS region — via remote engine
  execution. Critical for data-residency / cost-optimization use cases.
- **DataStage on AWS** (GA Jan 2026): fully managed DataStage in AWS, with
  serverless or remote engine compute. Native AWS service catalog entry.
- **DataStage now on IBM Cloud (Dallas + Frankfurt) and AWS (Mumbai)** as
  of early 2026. Expansion ongoing.
- **AI-driven observability**: Databand's "issue detection + remediation"
  now uses AI to identify root cause + recommend fixes for DataStage job
  failures (Jan 2026 GA).
- **Unified connector library**: same connection works in batch + stream +
  replication. New 2026 connectors: OpenSearch, Trino, ClickHouse, DynamoDB,
  Aurora MySQL, plus enhancements to Snowflake, Kafka, Salesforce.
- **OpenLineage native producer**: every pipeline emits OpenLineage events
  into watsonx.data intelligence automatically.

## The 7 IBM-only differentiators

1. **Unified control plane across 5 integration styles.** Informatica
   tries (IICS + CDC + DEI), but you assemble three+ products.
   Fivetran/Airbyte are extract-only. Dagster/Prefect are orchestration,
   not transformation.
2. **AI pipeline assistant built on Granite 3.1.** Describe in natural
   language; generates ETL flows + recommends operators + surfaces docs.
3. **DataStage heritage = enterprise-grade ETL.** 30+ years of optimized
   parallel processing, push-down to source DBs, complex transforms.
   Modern Fivetran/Airbyte don't do real transformation.
4. **Unstructured Data Integration is native.** PDFs → entities + vector
   embeddings → Milvus or Elasticsearch in one flow. Critical for RAG
   data prep. Informatica + Talend don't do this natively.
5. **AI observability** (Databand-derived) detects + remediates pipeline
   failures with AI. Pipeline ops cost reduction.
6. **Hybrid execution** — design once, run anywhere (SaaS, on-prem,
   another cloud). Informatica IICS forces compute in their cloud.
7. **OpenLineage native** — automatic lineage emission to watsonx.data
   intelligence. Most competitors require a separate Manta / OpenLineage
   import step.

## Competitive lightning round

| Competitor | Where they win | Where we win |
|---|---|---|
| **Informatica (IICS + CDC + EDC)** | Install base, breadth | One control plane vs 3; gen-AI assistant; deeper unstructured; cheaper for ELT-heavy patterns; OpenLineage native |
| **Fivetran** | SaaS UX, EL-only simplicity | We do batch + stream + CDC + obs + unstructured (Fivetran is EL only); on-prem option; transformation; AI assistant |
| **Matillion** | Cloud-native ELT, dbt friendly | Multi-style; AI assistant; native streaming + CDC; hybrid deploy; tighter integration to watsonx.data |
| **dbt Cloud** | T-only, modern UX | Full pipeline coverage (E + L + T + stream + CDC); we also have a dbt-watsonx-presto adapter, so dbt works *with* us, not against us |
| **AWS Glue + DMS** | AWS-native, serverless | Cross-cloud + on-prem; unified UI; AI assistant; DataStage's transformation depth; observability |
| **Azure Data Factory** | Azure-native | Cross-cloud; richer transformation; AI assistant; observability built-in |
| **Airbyte / Meltano (open source)** | Free, modern UX | Enterprise SLA; gen-AI; unstructured; AI observability; hybrid execution |
| **Talend** | Open core, multi-style | One control plane (Talend is multi-product); modern AI; OpenLineage native; tighter Iceberg/Spark integration |
| **StreamSets standalone (legacy)** | Familiar UX for existing customers | Now part of watsonx.data integration — same product, more capabilities, free upgrade path |

## Discovery questions

1. "How many distinct integration tools do you have in production today — batch ETL, streaming, CDC, observability, transformation?" (Sets up the consolidation pitch — 87% have 3+.)
2. "Who builds your data pipelines today? Engineers only, or do business analysts contribute?" (Sets up AI assistant.)
3. "What percent of your pipeline budget is operations / firefighting vs new development?" (Sets up Databand observability — typically 50%+.)
4. "Where do your pipelines run today — on-prem, one cloud, multi-cloud?" (Sets up hybrid execution.)
5. "What are you doing with unstructured data — PDFs, support tickets, contracts — for AI?" (Sets up UDI.)
6. "Do you have DataStage already? On-prem? Cloud Pak for Data?" (Existing customer — easy upgrade motion.)
7. "Are you ingesting Kafka topics into your warehouse today? How?" (Sets up Confluent Tableflow → watsonx.data integration replicator pattern.)

## Objections + responses

| Objection | Response |
|---|---|
| "We're a Fivetran shop, it just works." | "Fivetran is great at EL. The moment you need real transformation, CDC for non-Postgres sources, streaming, observability, or unstructured data, you start adding tools. watsonx.data integration is one tool for all five. We'll show you the bill + headcount comparison." |
| "Why move off Informatica?" | "Many of our customers don't move — they consolidate. They migrate IICS workloads to watsonx.data integration over 12–24 months and decommission the others (CDC, EDC) at renewal. The AI assistant + unstructured + OpenLineage are the value adds." |
| "I'm not buying ETL anymore, I'm doing ELT in Snowflake / Databricks." | "Great — DataStage does ELT pushdown to Snowflake, Databricks, watsonx.data Spark, and BigQuery. You author once and choose the execution target. Plus you get streaming + CDC + observability that ELT alone doesn't give you." |
| "DataStage is legacy." | "DataStage was rewritten cloud-native in 2020 and is now in active investment — AI pipeline assistant, hybrid execution, AWS SaaS launched in 2026. The brand is 30 years old; the product is not the same product." |
| "AI pipeline assistant — is it really useful?" | "It's GA for DataStage and works on Granite 3.1. Customers report 30–50% faster pipeline development for batch ETL. Best for net-new pipelines; less impressive on refactoring existing ones. Roadmap expanding to streaming + CDC in 2026." |
| "We use dbt." | "dbt is fine — dbt-watsonx-presto adapter ships with us. The question is what feeds dbt. watsonx.data integration handles the E + L + streaming + CDC, dbt does the T. They complement; you don't have to pick." |

## Demo flow (15 minutes)

1. **(3 min) Open the watsonx.data integration overview.** Show the 5
   integration styles tiles. Click into DataStage.
2. **(3 min) Build a pipeline with the AI assistant.** Type: *"Read
   payments from S3, deduplicate, join with customer master from Db2,
   write to iceberg_finance.mart.payments_clean."* Show the generated
   flow. Edit one operator.
3. **(2 min) Switch to StreamSets**, show a Kafka → Iceberg streaming
   flow. Click "Preview" to show records flowing.
4. **(2 min) Open Data Replication.** Configure a Db2 → Kafka CDC.
   Highlight log-based vs trigger-based.
5. **(2 min) Open Data Observability (Databand).** Show a recent failed
   DataStage job with AI-recommended remediation.
6. **(2 min) Open Unstructured Data Integration.** Show a PDF flow:
   ingest → classify → extract entities → write to Milvus + Iceberg
   entities table for RAG.
7. **(1 min) Show the lineage graph** in watsonx.data intelligence —
   every pipeline above appears automatically via OpenLineage.

## Business outcomes

| Outcome | Proof point | Quantified |
|---|---|---|
| **Cost optimization** | Tool consolidation (87% have 3+) | 30–50% integration TCO reduction (validate in VA) |
| **AI readiness** | UDI + native vector output | Time-to-RAG cut from months to weeks |
| **Regulatory compliance** | OpenLineage + watsonx.data intelligence | Full pipeline lineage; AI-data provenance |
| **Time-to-insight** | AI pipeline assistant + hybrid execution | 30–50% faster pipeline dev |

## Sales play (Americas: "Data Integration")

1. **Trigger**: Informatica / Fivetran / Talend renewal, gen-AI initiative
   needing unstructured prep, DataStage on-prem customer needing SaaS,
   M&A pipeline consolidation, observed pipeline-failure pain.
2. **Open**: 4-week assessment — inventory existing integration tools,
   quantify operations cost, identify migration sequence.
3. **Pilot**: 30-day SaaS trial — migrate 2-3 high-value pipelines and
   measure dev time + observability impact.
4. **Land**: 12-month subscription with consumption-based pricing.
   Often paired with watsonx.data (the lakehouse the pipelines feed).
5. **Expand**: layer in watsonx.data intelligence (governance of the
   pipeline outputs), Confluent (the streaming source), watsonx.ai
   (consumes the unstructured + vector output).

## Sub-component sales tips

### DataStage as a Service on AWS (Jan 2026)

- Listed in AWS Marketplace.
- Serverless or remote engine execution.
- Win condition: AWS-heavy customers who still need DataStage's
  enterprise ETL depth. Compete with Glue + DMS.

### Unstructured Data Integration

- This is the gen-AI accelerator. Prospects building RAG over PDFs,
  support tickets, contracts, etc.
- Demo the "PDF → entities table + vector store" flow.
- Pairs with watsonx.ai (the model) and Milvus (the vector store).

### Data Observability (Databand)

- Sell on the pain question: "How often does a pipeline fail and you
  find out from a BI user, not from monitoring?"
- AI issue detection + remediation is unique in the market.
- Often the wedge that opens a broader watsonx.data integration deal.

## Where to go deep

- Product page: <https://www.ibm.com/products/watsonx-data-integration>
- Announcements (latest cap launches):
  - DataStage on AWS GA: <https://www.ibm.com/new/announcements/start-your-journey-with-ibm-watsonx-data-integration-with-elt-etl-capabilities-on-aws-today>
  - Original launch: <https://www.ibm.com/new/announcements/welcome-to-ibm-watsonx-data-integration>
- AI assistant docs: search "data integration assistant Granite 3.1"
- Hands-on: spin up a SaaS trial, build one DataStage flow + one StreamSets
  flow using the AI assistant
- Competitive depth: `competitive.md` §3 (Informatica, Fivetran, Matillion, AWS Glue)
# Pillar 4 — Real-Time Streaming: Confluent + watsonx.data

## The headline shift (memorize)

**IBM completed the acquisition of Confluent in March 2026.** Confluent is
now an IBM product. This dramatically changes the streaming pitch — IBM
is the only vendor with the full **streaming + governed lakehouse + AI**
stack from a single vendor.

If you remember nothing else from this doc, remember:

> "Confluent streams the events. watsonx.data integration moves and
> transforms them. watsonx.data lands and queries them as Iceberg.
> watsonx.data intelligence governs the whole flow. watsonx.ai reasons
> over the result. **All four are IBM now.** That's a stack our
> competitors cannot match."

## 60-second elevator pitch

> "Eighty percent of businesses make decisions on stale data. Confluent
> — now part of IBM — is the Kafka-based event streaming platform that
> moves your operational data in real time across the enterprise. Combine
> it with **Confluent Tableflow**, which automatically converts any
> Kafka topic into a query-ready Apache Iceberg table, and suddenly
> every event in your business — payments, orders, sensor readings,
> support tickets — is available for governed zero-copy query in
> watsonx.data Presto or Spark, in seconds. No copy. No ETL. Plus our
> integration with IBM MQ, webMethods, and IBM Z means you can extend
> event streaming into the most mission-critical systems on earth,
> including the mainframes that still run 70% of global financial
> transactions."

## Key facts to drop in calls

- **Confluent is IBM**. Acquisition completed March 2026. Same teams,
  same product, now in IBM's portfolio with bundled commercial terms.
- **Confluent Tableflow** auto-materializes Kafka topics as Iceberg
  tables. Storage options: Confluent-managed (AWS S3) or
  customer-owned (S3, Azure Blob, GCS).
- **Zero-copy query**: watsonx.data Presto / Spark reads the Iceberg
  tables produced by Tableflow without copying data. Read-only from
  watsonx.data; writes happen by publishing to the Kafka topic.
- **Schema Registry** (Confluent core): versioned schemas, evolution
  rules, enforces compatibility. Critical for governance — every event
  has a contract.
- **Stream processing**: Apache Flink (Confluent Cloud-native), KSQL,
  Kafka Streams. Real-time transformations before data lands.
- **Connectors ecosystem**: 120+ pre-built Kafka Connect connectors for
  databases, SaaS, cloud services. Reduces custom integration code.
- **IBM Z integration**: Kafka SDK for IBM Z, IBM Z Digital Integration
  Hub, IBM Data Gate. Stream events directly from mainframe transactions.
- **IBM MQ integration**: bridge MQ + Kafka for reliable hybrid messaging.
- **Hybrid + multi-cloud**: Confluent Cloud (managed on AWS, Azure, GCP),
  Confluent Platform (self-managed on-prem), Confluent Kubernetes
  operator. Same product, three deployment models.

## The architecture diagram (sketch on a whiteboard in every meeting)

```
    Mainframe         Operational         SaaS / APIs        IoT / sensors
    (IBM Z)             apps & DBs                              & devices
        │                  │                  │                    │
        ▼                  ▼                  ▼                    ▼
    ┌─────────────────────────────────────────────────────────────────┐
    │                  Confluent (Kafka)                               │
    │   • Topics       • Schema Registry      • Stream processing      │
    │   • Connect      • Stream Governance     (Flink, KSQL)           │
    └─────────────────────────────┬────────────────────────────────────┘
                                  │
                  ┌───────────────┴───────────────┐
                  ▼                               ▼
        Confluent Tableflow              IBM MQ / webMethods
        (Kafka → Iceberg)                (reliable messaging,
                  │                       hybrid integration)
                  ▼
    ┌─────────────────────────────────────────────────────────────────┐
    │              watsonx.data (Iceberg + Presto + Spark)             │
    │              watsonx.data intelligence (governance)              │
    │              watsonx.ai (RAG / models / agents)                  │
    └──────────────────────────────────────────────────────────────────┘
```

## The 6 IBM-only differentiators

1. **Single vendor for streaming + governed lakehouse + AI.** Nobody
   else has all three. Snowflake doesn't own Kafka; Databricks doesn't
   own Kafka; AWS has MSK but not the SaaS Kafka leader; Azure has
   Event Hubs (Kafka-compatible) but not the governance + lakehouse.
2. **Confluent Tableflow → Iceberg → watsonx.data**: events become
   queryable as Iceberg tables in seconds, zero copy. **Real-time data
   becomes governed data without ETL.**
3. **Schema Registry + watsonx.data intelligence integration**: Confluent
   schemas feed the catalog automatically. Stream contracts are governed
   the same way as table schemas.
4. **IBM Z extensibility**: only IBM can stream events directly from
   IBM Z mainframes via Kafka SDK + Data Gate. Critical for FSI customers
   in the Southeast region (banks, insurers in Charlotte, Atlanta,
   Nashville).
5. **IBM MQ + Confluent**: hybrid messaging. Many enterprises have both;
   IBM now sells + supports both with a unified ownership story.
6. **Hybrid + multi-cloud Confluent**: same SaaS UX on AWS, Azure, GCP;
   self-managed Confluent Platform on-prem; OpenShift operator. Matches
   IBM's hybrid story.

## Competitive lightning round

| Competitor | Where they win | Where we win |
|---|---|---|
| **Amazon MSK / MSK Serverless** | AWS-native, cheap baseline pricing | Multi-cloud + on-prem; Schema Registry + Stream Governance built-in (MSK requires bolt-ons); Tableflow → Iceberg; deeper Flink integration; richer ecosystem |
| **Amazon Kinesis** | AWS-native, simple | Standard Kafka API (Kinesis is proprietary); ecosystem; multi-cloud; richer stream processing |
| **Azure Event Hubs** (Kafka-compatible mode) | Azure-native, low cost | Production-grade Kafka semantics (Event Hubs has known compatibility gaps); Schema Registry; Flink; multi-cloud |
| **GCP Pub/Sub + Dataflow** | GCP-native | Standard Kafka API; ecosystem; multi-cloud; Tableflow → Iceberg |
| **Redpanda** | Kafka-API drop-in, lower latency, single binary | Confluent's ecosystem (Connect, Schema Registry, Stream Governance, Tableflow); enterprise track record; IBM commercial relationship |
| **Apache Kafka (self-managed, OSS)** | Free, full control | Operational burden eliminated; Tableflow, Schema Registry, Stream Governance, RBAC, monitoring; 99.99% SLA; security patches; ~80% lower TCO once you cost in operations |
| **WarpStream** (S3-backed Kafka) | Cheap storage, zero ZooKeeper | Confluent commercial maturity; ecosystem; Tableflow native; multi-region active-active |
| **IBM Event Streams (legacy IBM Kafka)** | Existing IBM customers | Confluent replaces this going forward; positioned as the upgrade path |

## Discovery questions

1. "How much real-time data flows through your business today, and what fraction lands in your analytics environment within minutes vs hours vs days?"
2. "Are you running Kafka in production today? Self-managed, MSK, Confluent, or another?"
3. "How do your applications and analytics teams currently share streaming data — separate copies, or one stream multiple consumers?"
4. "What use cases require real-time data today: fraud, customer 360, supply chain, IoT, logistics?"
5. "Do you have IBM Z / mainframe applications? How are those events made available to downstream systems?"
6. "Are you running Apache Flink / KSQL / Kafka Streams for real-time transformations?"
7. "What's your schema management story? Do you have a Schema Registry today?"

## Objections + responses

| Objection | Response |
|---|---|
| "We're MSK, why switch?" | "Three reasons: (1) Tableflow → Iceberg → watsonx.data — instant analytics on streaming data with no ETL, only available on Confluent. (2) Schema Registry + Stream Governance are first-class — MSK requires bolt-ons. (3) Now that IBM owns Confluent, you get bundled commercial terms across the data stack." |
| "Open-source Kafka is free." | "Free at the binary level. Operations + security + compliance + Schema Registry + Connect + Flink at enterprise scale typically costs 3–5× a Confluent subscription in headcount. We have customer case studies showing 60–80% TCO reduction at scale." |
| "Why care about Tableflow if we already have a pipeline?" | "Tableflow eliminates the pipeline for analytics use cases. A topic becomes an Iceberg table queryable from watsonx.data in seconds, no DataStage flow needed. Pipelines still exist for operational systems-to-systems; Tableflow handles analytics." |
| "Confluent is expensive." | "Confluent Cloud is consumption-based; you pay for throughput + storage. At enterprise scale we typically beat the all-in cost of self-managed Kafka. For the analytics path, Tableflow eliminates separate ETL spend. Let us model your spend in a 4-week assessment." |
| "We use Pub/Sub / Event Hubs / Kinesis because we're [GCP/Azure/AWS]-only." | "Confluent Cloud runs natively on AWS, Azure, and GCP. Same SaaS experience. If you're multi-cloud or moving multi-cloud, Confluent is the only Kafka that travels with you." |
| "We tried Confluent — too complex." | "The new Stream Governance suite is reorganized around use-case-driven workflows. Many of our 2024+ customers report 50% faster time-to-production vs the 2022-era Confluent experience. Worth a refresh." |

## Demo flow (15 minutes)

1. **(2 min) Open Confluent Cloud.** Show a cluster, a few topics
   (`payments`, `orders`, `support_tickets`).
2. **(2 min) Show Schema Registry.** Versioned schema for `payments`,
   compatibility evolution rules.
3. **(2 min) Show a Connect connector.** E.g., Postgres CDC → topic.
   Highlight one of 120+ pre-built connectors.
4. **(2 min) Show a Flink job.** A real-time aggregation: payments
   sum-by-customer in a 5-minute tumbling window.
5. **(3 min) Enable Tableflow on `payments`.** Show the topic
   materializing as an Iceberg table.
6. **(2 min) Switch to watsonx.data Presto.** Query the Tableflow-
   produced Iceberg table — fresh, governed, joinable with other
   Iceberg tables. Zero-copy.
7. **(2 min) Open watsonx.data intelligence.** Show the Confluent topic
   appearing in the catalog with its schema, lineage from Postgres source
   → Confluent → Tableflow → Iceberg → BI dashboard.

## Business outcomes

| Outcome | Proof | Quantified |
|---|---|---|
| **Time-to-insight** | Tableflow → Iceberg | Stale data → real-time (80% → 0%) |
| **Cost optimization** | Eliminates analytics ETL for streams | 30–60% pipeline cost reduction (validate in VA) |
| **AI readiness** | Real-time data for agents | AI agents act on current state, not yesterday's batch |
| **Regulatory compliance** | Schema Registry + lineage to watsonx.data intelligence | Auditable event contracts; AI-data provenance |

## Sales play (Americas: "Real-Time Streaming")

1. **Trigger**: customer is on MSK / Kinesis / self-managed Kafka with
   pain (cost, operations, governance), or has a real-time use case
   (fraud, customer 360, supply chain), or is building AI agents that
   need fresh data.
2. **Open**: Confluent + IBM joint value assessment — quantify Kafka
   ops cost, real-time ROI, ETL elimination via Tableflow.
3. **Pilot**: 30-day Confluent Cloud trial + Tableflow + watsonx.data
   federated query. Pick one real-time use case (typically fraud or
   customer events).
4. **Land**: Confluent Cloud subscription, often as part of a broader
   IBM data-platform commit.
5. **Expand**: layer in watsonx.data (the lakehouse the Tableflow feeds),
   watsonx.data intelligence (governance), watsonx.data integration (CDC
   replication for non-streaming sources), watsonx.ai (agents over the
   real-time data).

## Industry use cases (Southeast territory relevance)

- **Financial Services** (Charlotte, Atlanta, Nashville banks): real-time
  fraud detection, transaction monitoring, regulatory reporting. IBM Z
  mainframe extension to Kafka is a unique IBM differentiator vs
  Confluent-alone.
- **Healthcare** (Nashville hospital systems, Atlanta Emory, Carolinas
  HealthCare): patient event streams, claims processing, real-time
  clinical alerts. Governance compliance critical.
- **Retail / Logistics** (Atlanta UPS, Home Depot, Delta): supply-chain
  visibility, real-time inventory, customer 360.
- **Manufacturing / Auto** (BMW Spartanburg, Volvo, Mercedes-Benz USA):
  IoT sensor streams, predictive maintenance.
- **Public Sector** (state agencies in all 5 states): citizen services,
  fraud, modernization of legacy mainframe-era systems.

## Where to go deep

- IBM + Confluent announcement: <https://www.ibm.com/new/announcements/ibm-and-confluent-announce-ability-to-connect-process-and-govern-real-time-data-for-applications-and-ai-agents>
- Confluent Tableflow docs: <https://docs.confluent.io/cloud/current/topics/tableflow/overview.html>
- IBM docs on Tableflow in watsonx.data: <https://www.ibm.com/docs/en/watsonxdata/standard/2.3.x?topic=integrations-integrating-confluent-tableflow-in-watsonxdata>
- Hands-on: free Confluent Cloud + watsonx.data Lite; enable Tableflow on
  a topic; query from Presto
- IBM Z + Confluent: ask for the IBM Z Digital Integration Hub deck
- Competitive depth: `competitive.md` §4 (MSK, Kinesis, Redpanda, Event Hubs)
# The Cross-Portfolio Story

The JD explicitly: "Cross-portfolio: how all four products work together
to deliver governed, real-time, AI-ready data across hybrid environments."

This is the **single most important pitch in the role**. Customers can
buy any one of the four pillars; selling all four is the SME job.

## The one-sentence integrated story

> "IBM is the only vendor with the complete stack — Confluent for
> real-time event streaming, watsonx.data integration for batch + CDC
> + observability + unstructured, watsonx.data for the open Iceberg
> lakehouse with multi-engine query, watsonx.data intelligence for
> governance + lineage + data products + AI lineage, and watsonx.ai
> for the foundation models — all under one commercial relationship,
> deployable hybrid across IBM Cloud, AWS, Azure, GCP, and on-premises
> OpenShift."

## The architecture diagram (whiteboard in every meeting)

```
                            ┌───────────────────────────────────┐
                            │   Business outcomes:              │
                            │   • Cost optimization             │
                            │   • AI readiness                  │
                            │   • Regulatory compliance         │
                            │   • Time-to-insight               │
                            └─────────────┬─────────────────────┘
                                          │
                            ┌─────────────▼─────────────────────┐
                            │      watsonx.ai                   │
                            │   Foundation models · Agents      │
                            │   Prompt Lab · Tuning · RAG       │
                            │   AI factsheets                   │
                            └─────────────┬─────────────────────┘
                                          │ governed prompts + data
                            ┌─────────────▼─────────────────────┐
                            │   watsonx.data intelligence        │
                            │   Catalog · Glossary · Quality    │
                            │   Lineage (Manta) · Data Products │
                            │   AI lineage · Knowledge          │
                            │   Accelerators · Intelligence Agent│
                            └─────────────┬─────────────────────┘
                                          │ in-engine policy via CPG
                            ┌─────────────▼─────────────────────┐
                            │       watsonx.data                 │
                            │   Iceberg · Presto · Spark · Milvus│
                            │   MDS (Iceberg REST + Unity APIs) │
                            │   Hybrid: IBM Cloud, AWS, on-prem │
                            └─────────────┬─────────────────────┘
                                          │
              ┌───────────────────────────┴──────────────────┐
              │                                              │
   ┌──────────▼──────────┐                       ┌───────────▼─────────┐
   │  watsonx.data       │                       │     Confluent       │
   │  integration        │                       │   (IBM-owned 2026)  │
   │                     │                       │                     │
   │  DataStage (batch)  │                       │   Kafka · Connect   │
   │  StreamSets (stream)│                       │   Schema Registry   │
   │  Data Replication   │                       │   Flink · KSQL      │
   │  Databand (observ.) │                       │   Stream Governance │
   │  Unstructured (UDI) │◀──────────────────────│   Tableflow         │
   │  AI Pipeline        │     real-time         │   → Iceberg         │
   │  Assistant          │     events stream     │                     │
   └─────────────────────┘                       └─────────────────────┘
              │                                              │
              ▼                                              ▼
       Source systems                              IBM Z · IBM MQ · webMethods
   (warehouses, DBs, SaaS,                        (mainframe, hybrid messaging,
    files, PDFs, unstructured)                     app integration)
```

## The 15-minute integrated demo flow

Use this in any first cross-portfolio meeting. It touches all 4 pillars
+ watsonx.ai, in a coherent business narrative.

### Setup: Customer 360 + real-time fraud (FSI scenario — most common in Southeast territory)

Pre-stage the demo environment with:
- Confluent Cloud cluster with `transactions` and `customers` topics.
- Tableflow enabled on both topics → Iceberg.
- watsonx.data with `iceberg_finance` catalog attached to Presto + Spark.
- watsonx.data intelligence project with a Customer 360 glossary.
- watsonx.ai project with a Granite-based fraud-detection prompt.
- One DataStage flow loading historical transactions from Db2.
- One StreamSets flow streaming application events.

### Demo script

**Minute 1–2: The story**
> "Let me show you how a real-time customer 360 + fraud detection
> stack works end-to-end on IBM. We'll touch all four products in 15
> minutes."

**Minute 3–4: Confluent + Tableflow** (real-time ingestion)
- Open Confluent Cloud. Show topics `transactions`, `customers`.
- Show Schema Registry — `transactions` has a v3 schema with backwards
  compatibility.
- Click on `transactions` → Enable Tableflow → show it appearing as an
  Iceberg table.
- *Talking point*: "Every event in your business — payments, customer
  updates, app events — is now a queryable Iceberg table in seconds.
  Zero ETL."

**Minute 5–7: watsonx.data integration** (batch + unstructured)
- Open watsonx.data integration. Show the DataStage flow:
  `Db2 → join with Salesforce → Iceberg`. Highlight the AI pipeline
  assistant.
- Open the UDI flow: PDF support tickets → entity extraction →
  embeddings to Milvus.
- *Talking point*: "Real-time events from Confluent + batch history
  from DataStage + unstructured docs via UDI — all flow into the same
  governed lakehouse."

**Minute 8–10: watsonx.data** (lakehouse query)
- Open watsonx.data console. Show `iceberg_finance` catalog with the
  Tableflow tables, DataStage outputs, and Milvus collection.
- Run a Presto query: `SELECT c.name, c.segment, SUM(t.amount) ...`
  joining real-time Tableflow data with batch customer master.
- *Talking point*: "One query, one Iceberg lakehouse, sub-second
  results across batch + real-time data."

**Minute 11–12: watsonx.data intelligence** (governance + lineage)
- Switch to watsonx.data intelligence. Open the same `transactions`
  table.
- Show: business glossary terms attached, classifications (PII,
  Financial), data product published, lineage graph from Confluent
  topic → Tableflow → Iceberg → Presto query → BI dashboard.
- Show a column-masking policy on `card_number`. Run the Presto query
  as a non-privileged user — the column is masked.
- *Talking point*: "Governance lives in the engine, not the BI layer.
  Every event is auditable end-to-end. AI lineage tracks which model
  trained on which data under which policy."

**Minute 13–14: watsonx.ai** (the AI layer)
- Open watsonx.ai. Show the prompt template that calls a Granite model
  with the customer's recent transactions + historical patterns from
  the Iceberg table + RAG from the Milvus support-ticket embeddings.
- Show a factsheet: data sources, policies applied, model version,
  audit trail.
- *Talking point*: "The agent answers in seconds — and the answer is
  auditable, governed, and built on data from all four products
  working together."

**Minute 15: Close**
> "What you saw is one vendor, one architecture, one commercial
> relationship. All four products work this way out of the box, with
> shared connections, shared catalog, shared lineage, shared
> governance. Pick any starting point and the next 3 pillars are easy
> to add."

## The 5 cross-portfolio sales motions

These are the most common ways to land + expand the full portfolio.

### Motion 1: Lakehouse-led (Snowflake / Databricks displacement)

```
Land:    watsonx.data            (cold/warm displacement)
Expand:  → intelligence         (governance for the new data)
         → integration          (modernize ETL pipelines)
         → Confluent            (real-time ingestion)
         → watsonx.ai           (RAG on top)
```

### Motion 2: Intelligence-led (Collibra / Informatica displacement)

```
Land:    watsonx.data intelligence  (Customer 360 governance)
Expand:  → integration           (the pipelines that feed governance)
         → watsonx.data          (the lakehouse it governs)
         → Confluent             (real-time event lineage)
         → watsonx.ai            (AI factsheets)
```

### Motion 3: Integration-led (Informatica / Fivetran displacement)

```
Land:    watsonx.data integration   (pipeline consolidation)
Expand:  → intelligence          (governance for the pipeline outputs)
         → watsonx.data          (the target lakehouse)
         → Confluent             (streaming layer for non-batch)
         → watsonx.ai            (consumes the outputs)
```

### Motion 4: Streaming-led (MSK / Kinesis / self-managed Kafka displacement)

```
Land:    Confluent + Tableflow   (real-time governed events)
Expand:  → watsonx.data          (analytical lakehouse for the events)
         → intelligence          (event + lineage governance)
         → integration           (batch backfill via DataStage)
         → watsonx.ai            (real-time AI agents)
```

### Motion 5: AI-led (gen-AI initiative without a data foundation)

```
Land:    watsonx.ai + Milvus     (RAG capability)
Expand:  → watsonx.data          (governed data for training/RAG)
         → intelligence          (AI lineage + factsheets)
         → integration           (data prep + unstructured)
         → Confluent             (real-time data for agents)
```

## The 4 outcomes story (use in every executive deck)

| Business outcome | All 4 products contribute |
|---|---|
| **Cost optimization** | watsonx.data (50% TCO vs warehouse) + integration (tool consolidation) + Confluent (eliminate ETL via Tableflow) + intelligence (steward productivity) |
| **AI readiness** | watsonx.ai (the models) + Milvus in watsonx.data (vectors) + intelligence (AI lineage + governance) + integration (UDI for unstructured prep) + Confluent (real-time data for agents) |
| **Regulatory compliance** | intelligence (lineage + AI lineage) + watsonx.data (in-engine policy via CPG) + integration (OpenLineage) + Confluent (schema registry as contract) |
| **Time-to-insight** | watsonx.data (federation, multi-engine) + Confluent (real-time, no ETL via Tableflow) + integration (AI pipeline assistant) + intelligence (self-service data products) |

## The 7 differentiator-set (memorize, repeat in every meeting)

Across the entire portfolio, these are the things no single competitor
matches:

1. **Open lakehouse architecture** (Iceberg-first, dual catalog spec)
2. **Hybrid deployment** (SaaS + on-prem + multi-cloud, same product)
3. **AI-powered data engineering** (AI pipeline assistant + Data Intelligence Agent)
4. **Governed data products** (intelligence + in-engine policy + Data Product Hub)
5. **Real-time event streaming** (Confluent — and now IBM-owned)
6. **Three Gartner MQ Leader positions** in data intelligence
7. **Mainframe + cloud + AI in one stack** (IBM Z + Confluent + watsonx.data + watsonx.ai)

The JD calls these out by name in the Product Expertise pillar. They are
the standard answer to "why IBM."

## Sample 30-second elevator (for chance meetings)

> "I'm the data fabric SME for the Southeast. IBM completed the Confluent
> acquisition in March, so we now have the complete stack — streaming,
> lakehouse, integration, governance, and AI — under one vendor and one
> commercial relationship. We're seeing the most pull from CDOs trying
> to make AI work and CFOs trying to control warehouse costs. Either of
> those resonate with you?"

## Common cross-portfolio objections

| Objection | Response |
|---|---|
| "We don't want to buy everything from one vendor." | "Fair. You don't have to. Start with the pillar where the pain is sharpest. The products are open-standard (Iceberg, OpenLineage, Kafka) — you keep optionality. The expansion comes when you see the integration value: catalog + engine + pipelines + streaming sharing one metadata graph." |
| "This sounds like a lot to evaluate." | "It is — and we don't ask you to evaluate it all at once. The 4-week value assessment focuses on the 1–2 pillars closest to your pain. The cross-portfolio architecture diagram is so you see the path, not the day-one purchase." |
| "What if we want to swap one piece later?" | "Iceberg files, OpenLineage events, and Kafka topics are all portable. The integration layer is API-driven. You can replace any individual product later without re-platforming the rest. That's the open-architecture design point." |
| "We've heard IBM is slow." | "Look at the dates: watsonx.data intelligence launched May 2025, watsonx.data integration June 2025, Confluent acquisition completed March 2026, DataStage on AWS January 2026. That's a product per quarter. Pace has changed." |

## Tying it back to the JD's pillars

The JD lists four sales plays: Data Lakehouse, Data Intelligence, Data
Integration, Real-Time Streaming. The cross-portfolio story lets you:

- **Open** with any one of the four (whichever is the sharpest pain).
- **Frame** the entire portfolio in the executive deck.
- **Land** with one pilot, **expand** with VAs on the next 1–2 pillars
  the next quarter.
- **Hit your number** by averaging 2–3 pillars per deal vs single-pillar
  deals from a typical specialist.

This is what differentiates an SME from a product specialist. The JD is
explicit about this: the SME owns the full watsonx.data portfolio +
Confluent, not a single product.
# Competitive Battlecards

One-page-per-competitor format. Use these in pre-call prep and live
objection handling. Every battlecard answers four questions:

1. **What do they do well?** (Acknowledge first; you lose credibility if
   you trash them.)
2. **Where do we win?** (Your 3–5 closing arguments.)
3. **Discovery questions to expose their weaknesses.**
4. **Common traps + how to avoid them.**

---

## §1 Lakehouse competitors

### 1.1 Databricks

**Their pitch**: "Lakehouse platform" — Spark + Delta Lake (now also
Iceberg) + Unity Catalog + Mosaic AI + MLflow + DBSQL.

**What they do well**:
- Spark-native experience (notebooks, MLflow, model registry).
- Mosaic AI for model training + fine-tuning.
- Strong data-science persona affinity.
- Big install base, especially in ML-heavy enterprises.

**Where we win**:
- **Open Iceberg, not Unity-locked**: their Iceberg support runs *through*
  Unity Catalog, which is open spec but their commercial vehicle. Our
  MDS speaks both Iceberg REST AND Unity APIs — true openness, no lock-in.
- **Multi-engine, billed appropriately**: Presto for BI/federated SQL is
  cheaper than spinning a Spark cluster for every query. We let customers
  use the right engine per workload.
- **Hybrid deployment**: Databricks is SaaS only (Azure, AWS, GCP). We
  run on-prem too (OpenShift). FSI / healthcare / public-sector deals
  often require this.
- **Governance native via watsonx.data intelligence + CPG**, not via
  Unity (which is an add-on contract).
- **Cheaper for warm/cold data** — Spark-on-cluster is overkill for
  quarterly-read tables; Iceberg-on-COS with on-demand Presto is much
  cheaper.
- **Federation across 30+ sources** via Presto without re-ingest.
  Databricks Federated Queries exist but are newer and narrower.
- **IBM owns Confluent now** — the streaming + lakehouse story is single-vendor.

**Discovery questions**:
- "What percent of your Databricks spend is on Spark cluster idle vs query time?"
- "How are you handling federated queries to systems Databricks doesn't ingest — Db2, Netezza, mainframe?"
- "Where does your governance live — Unity or a separate catalog?"
- "Is your Databricks contract going to renew on Iceberg or Delta?"

**Traps**:
- Don't argue "lakehouse architecture" — Databricks invented the term;
  you both have one. Argue *which lakehouse*.
- Don't dismiss Mosaic AI — it's real and well-funded. Counter with
  watsonx.ai's Granite + governance + factsheets story.
- Don't trash Spark; we run Spark natively in watsonx.data.

---

### 1.2 Snowflake

**Their pitch**: "Data Cloud" — managed SaaS warehouse with sharing,
Snowpark, Cortex AI, native apps.

**What they do well**:
- Best-in-class SaaS UX, near-zero administration.
- Cortex AI integrated (Cortex Search, Cortex Analyst, LLM functions).
- Strong BI tool ecosystem.
- Effortless scaling for hot workloads.

**Where we win**:
- **Iceberg-native, not bolt-on**: Snowflake added Iceberg in 2024 and
  it's still secondary to their native FDN format. We're Iceberg-first.
- **50%+ cheaper for warm and cold tiers**: Snowflake billing scales with
  compute *and* storage. Iceberg-on-S3 is dollars-per-TB; engines are
  pay-only-when-you-query.
- **Hybrid deployment**: Snowflake is SaaS only.
- **Federation across 30+ sources** without re-ingest. Snowflake
  encourages copying data in.
- **No vendor lock-in**: Iceberg files are readable by Spark, Trino,
  Athena, Databricks, anyone. Snowflake FDN is proprietary.
- **Multi-engine choice**: Presto for SQL, Spark for ETL/ML, Milvus for
  vectors. Snowflake forces Snowpark or Cortex.
- **IBM owns Confluent**, Snowflake doesn't own streaming. Tableflow →
  Iceberg → watsonx.data is a single-vendor real-time path.

**Discovery questions**:
- "What's your annual Snowflake bill, and what percent is on data read once a quarter or less?"
- "How are you handling Iceberg — keeping data in Snowflake FDN or migrating?"
- "Where do you run your most complex Spark ETL? Inside Snowpark or outside?"
- "When does your Snowflake contract come up for renewal?"

**Traps**:
- Don't claim performance parity on hot transactional BI — Snowflake is
  fast there. Concede that workload; target warm/cold + federation.
- Don't trash Cortex — it's genuinely good. Counter with
  watsonx.ai's hybrid deploy, custom-model BYOK, and factsheets.

---

### 1.3 AWS (Redshift + Glue + Athena + S3 + Bedrock)

**Their pitch**: "Use the AWS services you already pay for" — Redshift
for warehouse, Athena for ad-hoc SQL on S3, Glue for catalog + ETL,
Bedrock for AI. Lake Formation for governance.

**What they do well**:
- AWS-native, billed alongside everything else.
- Athena + Iceberg on S3 is genuinely cheap.
- Bedrock for many foundation models.
- Lake Formation for AWS-scoped governance.

**Where we win**:
- **One product vs six.** AWS makes you stitch Redshift + Athena + Glue +
  Lake Formation + EMR + Bedrock. We give you one console, one billing
  line, one support contract.
- **Multi-cloud + on-prem**: watsonx.data runs on AWS *and* IBM Cloud
  *and* on-prem. AWS-only customers becoming multi-cloud win with us.
- **Deeper governance**: Glue catalog is metadata-only; Lake Formation
  is bolt-on. We do in-engine column masking + lineage.
- **AI lineage**: our factsheets track which model trained on which
  dataset. Bedrock doesn't natively.
- **Confluent is IBM** — AWS doesn't own the Kafka leader; MSK is
  AWS-only.
- **No re-platform from existing IBM**: many large enterprises already
  have DataStage, Db2, watsonx.ai. Selling watsonx.data is incremental.

**Discovery questions**:
- "How many AWS services are involved in your current analytics + AI
  stack — Redshift, Athena, Glue, Lake Formation, EMR, Bedrock?"
- "Are you multi-cloud or planning to be? Any on-prem data residency
  requirements?"
- "How are you handling streaming today — MSK + Glue + Redshift, or
  something else?"

**Traps**:
- Don't underestimate the "AWS bill consolidation" pitch — it resonates
  with finance.
- AWS has dedicated co-sell teams; expect them on every call.

---

### 1.4 Google BigQuery / BigLake

**Their pitch**: BigQuery for serverless SQL warehouse; BigLake for
unified analytics across formats; Gemini integration.

**What they do well**:
- Excellent serverless SQL UX.
- Strong gen-AI tie-in (Gemini).
- Generous free tier.

**Where we win**: similar argument to AWS — multi-cloud, deeper
governance, Confluent ownership, on-prem option, IBM enterprise scale.
**Caveat**: BigLake supports Iceberg, but again it's their flavor.

---

### 1.5 Cloudera CDP

**Their pitch**: enterprise data platform with on-prem Hadoop heritage.

**What they do well**:
- Familiar to existing CDH/HDP customers.
- Open-source-friendly.
- Strong on-prem.

**Where we win**:
- Cloud-native (Cloudera's cloud story trails ours).
- Iceberg + Milvus + watsonx.ai integration — they lack a comparable
  AI-native stack.
- AI pipeline assistant, governance via watsonx.data intelligence.

---

### 1.6 Dremio

**Their pitch**: open lakehouse pure-play, query acceleration.

**What they do well**:
- Lightweight, Iceberg-first.
- Fast for federated queries.

**Where we win**:
- IBM scale and enterprise references.
- Full governance plane (Dremio doesn't have lineage/quality at scale).
- Streaming + Confluent integration.
- AI stack (Milvus, watsonx.ai).

---

## §2 Data Intelligence competitors

### 2.1 Collibra

**Their pitch**: enterprise data intelligence platform (DI Cloud); strong
in governance + catalog.

**What they do well**:
- Polished UX.
- Strong enterprise sales motion.
- Recognized brand in governance — Leader in Gartner DAGP MQ.

**Where we win**:
- **Three Gartner MQs vs their one**: we lead Aug Data Quality 2026,
  Metadata Mgmt 2025, DAGP 2025. They lead DAGP only.
- **Gen-AI native**: Data Intelligence Agent, glossary generation,
  Text2SQL. Collibra is adding gen-AI; we shipped it.
- **OpenLineage native producer**: our pipelines emit lineage natively;
  Collibra does import + connectors.
- **In-engine policy enforcement** via CPG — Collibra is policy
  authoring; enforcement happens elsewhere.
- **Manta lineage** is column-level out-of-the-box; Collibra's lineage
  is a separate product (Collibra Data Lineage).
- **Hybrid deployment** — Collibra is SaaS-only.
- **Knowledge Accelerators** pre-built industry glossaries.

**Discovery questions**:
- "How are you doing column-level lineage today, and across how many
  technologies?"
- "Is your governance policy authored in Collibra and enforced where?"
- "How are you handling AI lineage — model + training data + policy?"
- "When does your Collibra contract come up?"

---

### 2.2 Informatica (IDMC / EDC + Data Quality)

**Their pitch**: full data-management cloud (IDMC) — quality, catalog,
governance, MDM, integration.

**What they do well**:
- Broad portfolio.
- Strong install base, especially in FSI.
- Data quality heritage.

**Where we win**:
- **Three Gartner MQs vs their two.**
- **One integrated product** vs IDMC's many sub-products (you assemble).
- **Gen-AI assistants** native — Data Intelligence Agent + integration
  AI assistant.
- **Modern UX** — IDMC is improving but legacy debt is visible.
- **Tight integration with watsonx.data + watsonx.ai** — Informatica is
  cross-platform but not deeply integrated to any.
- **OpenLineage native** + Manta integration.

---

### 2.3 Alation

**Their pitch**: data intelligence platform; strong catalog + behavioral
analytics ("Alation Behavior IQ").

**What they do well**:
- Sleek UX.
- Behavior IQ for usage analytics.
- Active community.

**Where we win**:
- **Three Gartner MQs vs their zero.**
- Built-in lineage (Alation partners for it).
- Gen-AI native.
- In-engine policy enforcement.
- IBM enterprise scale + references.

---

### 2.4 Atlan

**Their pitch**: modern data workspace; data-products branding; fast-
growing startup.

**What they do well**:
- Beautiful UI.
- "Data products" framing.
- Active developer community.

**Where we win**:
- IBM scale, enterprise references, hybrid deploy.
- Three Gartner MQs vs zero.
- AI lineage + Manta.
- Knowledge Accelerators.

---

### 2.5 Microsoft Purview

**Their pitch**: Azure-bundled governance + compliance + DLP.

**What they do well**:
- Free / bundled with Azure.
- Compliance + DLP integration.
- M365 / Azure depth.

**Where we win**:
- Multi-cloud — Purview is Azure-anchored.
- Three Gartner MQs vs zero.
- Data products.
- Deeper lineage.
- In-engine policy at the lakehouse layer (Purview is metadata-only at
  the data layer).

---

## §3 Data Integration competitors

### 3.1 Informatica IICS / CDC / DEI

**Their pitch**: enterprise integration cloud — ETL, CDC, app integration,
mass ingestion.

**What they do well**:
- Install base (especially FSI).
- Broad connector library.
- Mature CDC.

**Where we win**:
- **One control plane** vs their many products (IICS + CDC + EDC + DEI).
- **AI pipeline assistant** on Granite 3.1 — they have Claire-AI but it's
  newer and less integrated.
- **Native unstructured data integration** — UDI for RAG pipelines.
- **Hybrid execution** — design-once-run-anywhere; IICS forces their cloud.
- **OpenLineage native** to watsonx.data intelligence.

---

### 3.2 Fivetran

**Their pitch**: zero-config EL connectors, modern SaaS.

**What they do well**:
- 400+ connectors, just works.
- Excellent UX.
- Fast time-to-first-pipeline.

**Where we win**:
- **Full pipeline coverage** (batch + streaming + CDC + observability +
  unstructured + T). Fivetran is EL only.
- **Real transformation depth** (DataStage's 30 years of parallel
  processing).
- **Hybrid execution** — Fivetran is SaaS only.
- **AI pipeline assistant** + observability + lineage.
- **Cost at scale** — Fivetran's per-row pricing gets expensive for
  high-volume sources; ours is consumption-based + bring-your-own-compute
  on hybrid.

---

### 3.3 Matillion

**Their pitch**: cloud-native ELT, dbt-friendly, Snowflake/Databricks-
focused.

**What they do well**:
- Cloud-native UX.
- Native dbt integration.
- Snowflake + Databricks ecosystem.

**Where we win**:
- Multi-style (batch + stream + CDC + obs + unstructured).
- AI assistant.
- Hybrid deploy.
- Tighter integration to watsonx.data + watsonx.data intelligence.

---

### 3.4 AWS Glue + DMS

**Their pitch**: AWS-native ETL (Glue) + CDC (DMS), serverless.

**What they do well**:
- AWS-native, serverless.
- Cheap baseline.
- DMS is mature CDC.

**Where we win**:
- Cross-cloud + on-prem (Glue is AWS-only).
- Unified UI vs Glue + DMS + Glue Catalog as 3 services.
- AI assistant.
- DataStage's transformation depth.
- Observability (Databand) — no Glue equivalent.

---

### 3.5 Azure Data Factory

**Their pitch**: Azure-native pipelines + mapping data flows.

**What they do well**:
- Azure-native, bundled.
- Synapse integration.

**Where we win**: same playbook as AWS Glue — cross-cloud, richer
transformation, AI assistant, observability.

---

### 3.6 Airbyte / Meltano (open source)

**Their pitch**: open-source EL connectors, free.

**What they do well**:
- Free.
- Modern UX.

**Where we win**:
- Enterprise SLA + support.
- AI assistant.
- Full pipeline coverage (Airbyte is EL only).
- Hybrid execution.
- Unstructured + observability.

---

### 3.7 Talend

**Their pitch**: open-core ETL + data quality + governance (now part of
Qlik).

**What they do well**:
- Open-core option.
- Long history.

**Where we win**:
- One control plane vs Talend's multiple products.
- Modern UX + gen-AI.
- Tighter Iceberg/Spark integration.
- OpenLineage native.

---

## §4 Real-Time Streaming competitors

### 4.1 Amazon MSK + MSK Serverless

**Their pitch**: managed Apache Kafka on AWS.

**What they do well**:
- AWS-native, simple billing.
- Low entry cost.
- Standard Kafka API.

**Where we win**:
- **Tableflow** → Iceberg → watsonx.data — analytics on streaming data
  with no ETL. MSK doesn't have an equivalent.
- **Schema Registry + Stream Governance** native (MSK requires bolt-ons
  like Glue Schema Registry).
- **Connect ecosystem** — Confluent has 120+ commercial connectors;
  MSK is OSS Connect.
- **Multi-cloud + on-prem** — MSK is AWS only.
- **Flink as a service** — MSK pairs with Kinesis Data Analytics or
  EMR Flink, less integrated than Confluent's Flink-as-a-service.

---

### 4.2 Amazon Kinesis

**Their pitch**: proprietary AWS streaming, simpler than Kafka.

**What they do well**:
- Simpler than Kafka.
- AWS-native.

**Where we win**:
- **Standard Kafka API** — portable, huge ecosystem; Kinesis is
  AWS-only and proprietary API.
- Multi-cloud + on-prem.
- Richer stream processing (Flink, KSQL).
- Schema Registry.
- Tableflow.

---

### 4.3 Azure Event Hubs (Kafka-compatible mode)

**Their pitch**: Azure-native streaming with Kafka API compatibility.

**What they do well**:
- Azure-native, low cost at small scale.
- Kafka API compatible mode.

**Where we win**:
- **Production-grade Kafka semantics** — Event Hubs has documented
  compatibility gaps (transactions, exactly-once, some protocols).
- Schema Registry + Stream Governance.
- Flink.
- Multi-cloud (Event Hubs is Azure only).
- Tableflow.

---

### 4.4 Google Pub/Sub + Dataflow

**Their pitch**: GCP-native messaging + stream processing.

**What they do well**:
- GCP-native.
- Dataflow is a strong Flink-like engine.

**Where we win**:
- Standard Kafka API.
- Multi-cloud.
- Confluent's broader ecosystem.
- Tableflow → Iceberg.

---

### 4.5 Redpanda

**Their pitch**: Kafka-API drop-in, lower latency, no ZooKeeper, single
binary.

**What they do well**:
- Kafka API compatibility.
- Lower operational footprint.
- Modern engineering.

**Where we win**:
- **Confluent ecosystem**: Connect, Schema Registry, Stream Governance,
  Tableflow, Flink-as-a-service. Redpanda has connectors but Confluent's
  ecosystem is materially deeper.
- Enterprise track record + 24/7 support.
- IBM commercial relationship.
- Tableflow → Iceberg.

---

### 4.6 Apache Kafka (self-managed, OSS)

**Their pitch**: free, open-source, full control.

**What they do well**:
- Free at the binary level.
- Full control.

**Where we win**:
- **Operational burden eliminated** — Confluent customers typically save
  60–80% in operational TCO at scale.
- Tableflow, Schema Registry, Stream Governance, RBAC, monitoring all
  managed.
- 99.99% SLA.
- Security patches, compliance.

---

### 4.7 WarpStream (S3-backed Kafka)

**Their pitch**: Kafka API but data lives in object storage; lower cost,
zero broker disk.

**What they do well**:
- Innovative S3-backed architecture.
- Lower cost for batch-heavy workloads.

**Where we win**:
- Confluent commercial maturity, enterprise ecosystem.
- Real-time latency (WarpStream trades latency for cost).
- Tableflow native (vs WarpStream's separate ingestion pattern).
- Multi-region active-active.

---

## §5 Cross-portfolio competitors

### 5.1 Databricks + Unity Catalog + Mosaic AI + LakeFlow

If a customer is going all-in on Databricks, you're competing against
the whole stack. Counter:

- **Open Iceberg + dual catalog (Iceberg REST + Unity APIs)** — not
  Unity-locked.
- **Multi-engine** vs Spark-everything.
- **IBM owns Confluent** — Databricks doesn't own streaming.
- **watsonx.ai + Granite + factsheets** — comparable to Mosaic, with
  hybrid deploy.
- **Hybrid deployment** — Databricks is SaaS only.

### 5.2 Snowflake + Cortex AI + Snowpark

- Three Gartner MQs in governance.
- IBM owns Confluent.
- Hybrid deploy.
- Open Iceberg first-class, not bolt-on.
- 50%+ cheaper for warm/cold.

### 5.3 Microsoft Fabric

Microsoft's unified analytics platform (Power BI + Synapse + Data
Factory + Purview + Fabric Data Engineer). The Azure equivalent of our
portfolio play.

- Multi-cloud + on-prem (Fabric is Azure-only).
- Three Gartner MQs in governance.
- IBM owns Confluent.
- Open Iceberg.
- Mature ETL (DataStage) vs newer Fabric Data Engineer.
- Knowledge Accelerators.

---

## Quick-reference: who to lead with

| If the customer says… | Lead with… |
|---|---|
| "Open lakehouse / Iceberg / Apache Polaris" | **watsonx.data** (Iceberg-first, multi-engine) |
| "We need a data catalog / governance / Collibra" | **watsonx.data intelligence** (3 MQs, gen-AI native) |
| "Our pipelines are a mess / Informatica too expensive" | **watsonx.data integration** (unified, AI assistant) |
| "Real-time / Kafka / streaming" | **Confluent + Tableflow + watsonx.data** |
| "AI / gen-AI / RAG" | **watsonx.ai + Milvus + watsonx.data** (with intelligence governance) |
| "Mainframe + modern" | **IBM Z + Confluent + watsonx.data integration** (only IBM does this end-to-end) |
| "All four" | **The integrated story** — see `cross-portfolio-story.md` |
# Value Assessment Methodology

The JD is explicit: **"Ensure operational rigor so that a value assessment
is part of all pilots and hands-on technology engagements."** A value
assessment (VA) isn't optional — it's the operational gate that turns a
demo into a deal.

This doc gives you:

1. The standard 4-week IBM VA methodology.
2. Per-pillar ROI frameworks you can lift into a slide deck.
3. Sample TCO models for the 4 most common displacement deals.
4. A checklist for partnering with the Americas Value Assessment team.

## The 4-week IBM Value Assessment

Standard motion, adjusted for territory and pillar scope.

### Week 1 — Discovery & scoping

**Deliverable**: a one-page "current state + pain map".

- Stakeholder interviews (3–5 people, mix of technical + business).
- Document the existing stack: warehouse(s), lake(s), integration tools,
  governance tools, streaming, AI. Get contract dates + spend.
- Capture the 3 highest-value workloads under discussion.
- Capture the 3 highest pain points (cost, performance, governance, AI
  readiness, regulatory).
- Identify the **executive sponsor** — without one, kill the VA early.

**Output**: 1-page current-state document, signed off by the sponsor.

### Week 2 — Solution mapping

**Deliverable**: a target-state architecture diagram + product mapping.

- For each pain point, map the IBM offering(s) that address it.
- Identify net-new vs displace-and-replace vs land-alongside motions.
- Identify which Americas sales play(s) apply (Lakehouse, Intelligence,
  Integration, Streaming).
- Identify the 2–3 quick wins (90-day pilots) vs the 12-month roadmap.

**Output**: target architecture slide + product-to-pain matrix.

### Week 3 — Quantification

**Deliverable**: a TCO + ROI model in Excel or the IBM Value Realization
tool.

- Pull current spend numbers from the customer (real or attested
  estimates — don't pull from competitor websites alone).
- Model future-state spend using the frameworks below.
- Build the ROI story: cost savings + productivity gains + risk
  mitigation + revenue lift (where applicable).
- Sensitivity-test the assumptions (best case / expected / worst case).

**Output**: TCO + ROI model with named assumptions.

### Week 4 — Executive presentation

**Deliverable**: a 10-slide executive readout.

- Slide 1: Executive summary (the ask + the ROI in 1 sentence).
- Slide 2: Current state + pain.
- Slide 3: Target state architecture.
- Slides 4–7: Per-pillar value (cost optimization, AI readiness,
  regulatory compliance, time-to-insight).
- Slide 8: ROI model summary (sensitivity table).
- Slide 9: Proposed pilot + success criteria.
- Slide 10: Path to commit + commercial structure.

**Output**: signed-off executive deck + an agreed pilot SOW.

### Operating rule

Every VA outputs **at minimum**: a current-state document, a TCO model,
an executive deck, and a pilot SOW. If you can't get to those four
artifacts in 4 weeks, the customer is not real and you should disengage.

---

## ROI frameworks per pillar

### Lakehouse (watsonx.data)

| Lever | How to quantify | Typical magnitude |
|---|---|---|
| **Warehouse TCO reduction** | (current warehouse spend) × (% of data that's warm/cold) × (50% savings factor) | 30–60% of current Snowflake/Databricks/Redshift bill |
| **ETL elimination via federation** | (# of ETL jobs deprecated) × (avg cost/job) | $20K–$200K / year per ETL stack |
| **Data engineer time** | (engineers FTE) × (% time on pipeline work) × (productivity boost from federation) | 10–30% FTE reclaimed |
| **AI infra consolidation** | Eliminate separate vector DB cost | $50K–$500K / year |
| **Risk avoidance** | If they don't have Iceberg, lock-in risk premium | Qualitative; quantify in expected re-platform cost |

**Forrester TEI study to cite**: 459% ROI / 50% TCO reduction on a
representative customer engagement. **Always cite the source** — saying
"50% off" without the study is hand-wavy.

### Intelligence (watsonx.data intelligence)

| Lever | How to quantify | Typical magnitude |
|---|---|---|
| **Steward productivity** | (# of stewards) × FTE cost × 110% productivity boost (IBM claim — validate) | $500K–$3M / year for mid-enterprise |
| **Engineer toil reduction** | (engineers) × (% time finding / documenting data) × 90% reduction | $300K–$2M / year |
| **Self-service for consumers** | (analysts) × FTE × (time waiting for data access) × 95% reduction | $200K–$1M / year |
| **Compliance fines avoided** | Probability × penalty × time horizon | Industry-specific (HIPAA $10K–$50K/violation; GDPR up to 4% of revenue) |
| **AI audit readiness** | Estimated cost of retrofitting AI lineage post-fact | $500K–$5M (named-customer reference) |

### Integration (watsonx.data integration)

| Lever | How to quantify | Typical magnitude |
|---|---|---|
| **Tool consolidation** | (current per-tool spend) × (% deprecated) | 30–50% integration line-item reduction |
| **Pipeline dev time** | (pipelines/year) × (hours/pipeline) × (AI assistant speedup ~30–50%) × FTE rate | $200K–$1M / year |
| **Operations / firefighting** | (% of integration team on firefighting) × (FTE × headcount) × (Databand reduction factor) | 30–50% reduction in pipeline ops |
| **Unstructured data prep** | Avoid building a custom RAG pipeline | $300K–$1M one-time + ongoing |

### Streaming (Confluent + watsonx.data)

| Lever | How to quantify | Typical magnitude |
|---|---|---|
| **Kafka operations cost** | If self-managed: (ops headcount × FTE) reduced 60–80% | $500K–$3M / year |
| **ETL elimination via Tableflow** | (current stream-to-warehouse pipelines) × (cost/pipeline) | $100K–$500K / year |
| **Revenue lift from real-time** | (% revenue affected by stale data) × (lift from real-time, typically 1–5%) | Industry-specific; can be huge for retail / FSI |
| **Fraud / risk avoidance** | (current fraud rate) × (transaction volume) × (real-time detection lift) | Often the single biggest line item in FSI |

---

## Sample TCO models

### Sample 1: Displacing Snowflake warm/cold tier

**Inputs (illustrative)**:
- Current Snowflake spend: $2M / year
- Estimated warm + cold tier: 70% of compute spend → $1.4M
- Estimated savings factor moving to Iceberg + Presto: 50% on that
  portion → **$700K / year savings**
- Add migration cost: 3 FTEs × 6 months × $200K = $300K (one-time)
- Year 1 net savings: $700K – $300K = **$400K**
- Year 2+ net savings: **$700K / year**

**Add to ROI**: federation eliminates 4 ETL pipelines (estimated $80K /
year), and lakehouse pricing scales linearly with data volume vs
Snowflake's compute-+-storage scaling.

### Sample 2: Replacing Informatica + Collibra + Talend with watsonx.data integration + intelligence

**Inputs (illustrative)**:
- Informatica IICS: $500K / year
- Collibra: $300K / year
- Talend (open-core support): $200K / year
- Combined: **$1M / year**
- Future state: watsonx.data integration + intelligence: $600K / year
- Annual savings: **$400K**
- Plus: 4 FTEs reclaimed from operating 3 tools: $800K / year
- **Total Year 2+: $1.2M / year**

### Sample 3: MSK + custom pipeline → Confluent + Tableflow

**Inputs (illustrative)**:
- MSK + dedicated ops: $1M / year (compute + 2 FTE managing)
- Custom stream-to-warehouse pipeline maintenance: $500K / year (2 FTE)
- Combined: **$1.5M / year**
- Future state: Confluent Cloud + Tableflow + watsonx.data: $900K / year
- Eliminate 4 FTEs of stream + pipeline operations: $800K / year
- **Annual savings: $1.4M / year**

### Sample 4: Greenfield AI / RAG initiative (no displacement)

**Inputs (illustrative)**:
- Cost of *not having* a governed AI data foundation: 6-month delay on
  RAG launch × $2M revenue opportunity / month delayed = $12M revenue
  delay
- Cost of getting it right with IBM portfolio: $800K subscription + $500K
  implementation
- **Net value: $10.7M acceleration**

This last model is **revenue lift**, not cost savings — usually the
strongest CFO argument when the customer has an active gen-AI initiative.

---

## Working with the Americas Value Assessment team

The JD says: "Align with the Americas Value Assessment team to scale
value assessment methodology across a growing number of client
engagements in territory."

**Internal team contacts** (update with names from #va-americas Slack):
- Americas VA Lead: TBD
- Pillar-specific VA leads: Lakehouse, Intelligence, Integration, Streaming
- Industry-specific VA leads: FSI, Healthcare, Public Sector,
  Manufacturing, Retail

**Engagement model**:
1. Open a VA ticket in Salesforce when a qualified opportunity hits
   "Discovery" stage.
2. VA team assigns a lead within 48h.
3. You + AE + SE + VA lead jointly run the 4-week motion.
4. VA team provides the Excel model template + benchmark data.
5. You deliver the executive presentation.

**What the VA team brings**:
- Industry benchmark data (typical Snowflake spend per TB, typical
  Informatica spend per pipeline, etc.).
- Pre-built TCO model templates.
- Forrester TEI / IDC study citations.
- Slide templates with executive language.
- Customer success references (anonymized).

**What you bring**:
- The discovery work (interviews, current-state).
- The territory + account context.
- The customer relationships.
- The pilot SOW + commercial structure.

---

## Anti-patterns to avoid

| Anti-pattern | Fix |
|---|---|
| VA with no executive sponsor | Kill it. Without sponsor it won't close. |
| VA that quantifies cost savings only | Add productivity, risk, and revenue levers. CFOs see through pure cost reduction. |
| VA without named customer reference | Pull from the IBM customer reference library; if none in the customer's industry, find adjacent. |
| Hand-wavy 50% claim with no source | Always cite Forrester TEI, Gartner MQ, IDC study, or named customer. |
| One-pillar VA when 2+ apply | Cross-portfolio always lifts the deal. Frame the whole portfolio even if you start with one. |
| 4-week VA that becomes 12-week VA | Scope tightly. If it slips, the customer isn't ready; revisit the qualification. |

---

## VA artifact checklist

Before you mark a VA "complete", verify:

- [ ] Current-state document signed off by sponsor.
- [ ] Target-state architecture slide.
- [ ] Product-to-pain matrix.
- [ ] TCO + ROI model with named assumptions + sensitivity.
- [ ] At least one Forrester/Gartner/customer-reference proof point per
  major claim.
- [ ] 10-slide executive readout delivered to the sponsor.
- [ ] Signed pilot SOW with success criteria + a champion + a timeline.
- [ ] Pilot kickoff date scheduled within 30 days of VA completion.

If any of these are missing, you haven't completed the VA — you've done
discovery. Don't claim "VA complete" in Salesforce until they're all done.
# Personas & Talk Tracks

The JD explicitly: "Ability to engage with both technical stakeholders
(data engineers, architects, CTOs) and business stakeholders (CDOs, CFOs,
line-of-business leaders)." Every meeting needs the message tuned to the
audience.

This doc gives you:

1. The 6 personas you'll meet across a typical Data Fabric deal.
2. Each persona's KPIs, pains, and "what wakes them up at 2am."
3. A 60-second pitch tuned to each.
4. The 3 questions to ask + the 3 questions to expect.
5. The pillar mix that resonates per persona.

## Persona map across the buying committee

| Persona | Role in deal | Tier | What they decide |
|---|---|---|---|
| **CDO** (Chief Data Officer) | Strategic sponsor | Executive | Whether to consolidate platforms; align to data strategy |
| **CIO / CTO** | Technical sponsor + procurement | Executive | Total platform spend; build vs buy |
| **CFO / Finance lead** | Economic buyer | Executive | TCO model; ROI; budget approval |
| **VP / Director of Data Engineering** | Technical champion | Manager | Day-to-day tool ownership; pilot lead |
| **Chief Data Architect / Principal Architect** | Technical evaluator | Practitioner | Architecture fit; integration patterns; lock-in risk |
| **Line-of-Business leader** | Outcome owner | Executive | Whether the platform delivers their business outcome (revenue, fraud, customer 360, etc.) |

---

## 1. CDO — Chief Data Officer

### KPIs
- % of data assets governed (cataloged + classified + quality-scored)
- Time-to-AI for new use cases
- Data product adoption (consumers using published data products)
- Regulatory audit readiness
- Cost per insight delivered

### What wakes them up at 2am
- AI initiatives that stall because data isn't ready (or compliant)
- Regulatory finding from a missing lineage trail
- "Data team isn't moving fast enough" complaint from the business
- Shadow data infrastructure proliferation in LOBs

### 60-second pitch
> "You're building an AI-first data strategy, but most CDOs we work with
> are stuck because AI fails when data lacks context. watsonx.data
> intelligence creates that context at scale — and it's a Leader in
> three Gartner Magic Quadrants. Combined with watsonx.data (the
> lakehouse) and watsonx.data integration (the pipelines that fill it),
> you get an AI-ready foundation that doesn't depend on consolidating
> every system — it federates and governs across what you already have."

### Lead pillar
**Intelligence first** (it's their org chart), then lakehouse, then
integration, then streaming.

### Discovery questions to ask
1. "What's the gap between your current data foundation and your AI ambition over the next 18 months?"
2. "If a regulator asked tomorrow which AI model trained on which dataset, how long would the answer take?"
3. "How many separate catalogs / governance tools exist across your org today?"

### Questions to expect
1. "How is this better than Collibra?" → 3 Gartner MQs vs their 1; gen-AI native; in-engine policy.
2. "How will this work alongside what we already have?" → OpenLineage native, hybrid deploy, federation.
3. "What's the time-to-value?" → 90-day pilot, 12-month ROI, Forrester proof.

---

## 2. CIO / CTO

### KPIs
- IT spend as % of revenue
- Vendor count (consolidation)
- Cloud spend efficiency
- Time to deliver new capabilities
- Security + compliance posture

### What wakes them up at 2am
- Audit / breach incident
- Multi-cloud sprawl
- "Why are we paying for so many overlapping tools?"
- Skills shortage (51% of orgs report negative impact)

### 60-second pitch
> "Most enterprises run 5+ tools to deliver analytics-ready, governed
> data — separate lakehouse, catalog, integration, streaming, and AI
> tools. IBM's portfolio collapses that into a single integrated platform
> that deploys in IBM Cloud, AWS, on-prem, or hybrid. You pay one
> commercial relationship, your team learns one product family, and
> with the Confluent acquisition in March 2026, we now own the entire
> streaming-to-AI stack."

### Lead pillar
**Cross-portfolio consolidation** — the integrated story is the pitch.

### Discovery questions to ask
1. "How many data + integration + streaming tools do you have in production today, and what's the combined annual spend?"
2. "Where's your data residency / sovereignty hardest constraint, and what tools meet it today?"
3. "What's your hybrid / multi-cloud strategy and which vendors actually deliver on it?"

### Questions to expect
1. "Why IBM over AWS/Azure/Google native?" → Multi-cloud + on-prem + open standards + Confluent ownership.
2. "What's the migration risk?" → Land-alongside, not rip-and-replace; Iceberg makes data portable; 90-day pilots with measurable success criteria.
3. "Skills — do my people need IBM-specific training?" → AI assistants (pipeline + intelligence) let business analysts contribute; standard Iceberg/Spark/Presto/Kafka skills transfer.

---

## 3. CFO / Finance lead

### KPIs
- TCO (total cost of ownership)
- ROI on technology investment
- Operating expense vs capital expense mix
- Budget forecasting accuracy
- License utilization

### What wakes them up at 2am
- Unexpected cloud bill spikes
- Multi-year subscriptions with low utilization
- "We're paying for capacity we don't use"
- Auditor findings on contracts / commitments

### 60-second pitch
> "The Forrester TEI study on watsonx.data measured 459% ROI and 50%
> TCO reduction vs the customer's prior warehouse-only model. We get
> there by letting you tier data — keep hot BI on Snowflake/Databricks
> where it works, move warm and cold to Iceberg on object storage where
> it's dollars per TB. Plus, by consolidating governance, integration,
> and streaming into our portfolio, customers typically eliminate
> 30–50% of their integration line items at renewal. The TCO model is
> validated and we'll run it against your specific spend in a 4-week
> assessment."

### Lead pillar
**Lakehouse** for cost-optimization narrative; cross-portfolio for
consolidation.

### Discovery questions to ask
1. "What's your current annual spend across warehouse, lake, integration, catalog, and streaming — and which contracts are up in the next 18 months?"
2. "What percent of that spend is on capacity that's idle or barely used?"
3. "What's your CFO's stance on multi-year commitments vs consumption pricing?"

### Questions to expect
1. "Show me the math." → Use `value-assessment.md` ROI frameworks; cite Forrester TEI; sensitivity test.
2. "What's the commercial structure?" → Consumption-based for SaaS; perpetual + S&S for on-prem; hybrid commercial term available.
3. "What's the floor commitment?" → Pilot is fixed-fee; production commit is annual with consumption true-up.

---

## 4. VP / Director of Data Engineering

### KPIs
- Pipeline reliability (% successful runs)
- Data freshness (SLA hit rate)
- New pipeline lead time
- Engineer ramp time
- Operations / firefighting % of team capacity

### What wakes them up at 2am
- A high-profile pipeline failure
- "Engineering can't keep up with business requests"
- Skills attrition
- Cloud bill spike from runaway query

### 60-second pitch
> "Data engineering teams typically spend 50%+ of their time maintaining
> pipelines, not building new ones. watsonx.data integration's AI
> pipeline assistant on Granite 3.1 generates pipelines from natural
> language — your engineers spend less time on glue code, more time on
> real data work. AI-driven observability (Databand) detects pipeline
> failures + recommends fixes. Combined with watsonx.data's multi-engine
> lakehouse, your team gets the right engine for each workload —
> Presto for SQL, Spark for ETL, Milvus for vectors — without
> managing 4 separate platforms."

### Lead pillar
**Integration first**, then lakehouse.

### Discovery questions to ask
1. "What's your team's split between net-new pipeline development vs maintaining existing pipelines?"
2. "How do you handle pipeline failures today — alerts, dashboards, manual?"
3. "What's the typical lead time from 'business request' to 'data in production'?"

### Questions to expect
1. "Is the AI pipeline assistant any good for complex transforms?" → 30–50% speedup for typical batch ETL; less impressive on edge cases (be honest); roadmap expanding to streaming + CDC.
2. "How does this compare to dbt + Fivetran?" → Complementary on dbt (we have a dbt-watsonx-presto adapter); replaces Fivetran for full pipeline coverage.
3. "Can my team learn it?" → Yes — DataStage paradigm is familiar; AI assistant lowers the bar; we provide training credits.

---

## 5. Chief Data Architect / Principal Architect

### KPIs
- Architecture fit (does the platform fit our reference patterns?)
- Lock-in risk
- Open-standard adherence
- Future-proofing (does this still work in 5 years?)
- Integration patterns to existing systems

### What wakes them up at 2am
- "We picked a proprietary platform and now can't leave"
- Engineering tickets to integrate yet another tool
- A pattern that worked at small scale breaking at production scale
- Architectural debt accumulating

### 60-second pitch
> "We made some specific architectural bets that I want to put in front
> of you. **One**: Iceberg-first table format, not a proprietary
> warehouse format — your data is portable. **Two**: dual-spec metadata
> service that speaks both Iceberg REST and Unity Catalog APIs. **Three**:
> in-engine policy enforcement via the Common Policy Gateway, not
> bolted-on BI-layer filtering. **Four**: OpenLineage native producers,
> not vendor lineage. **Five**: same product on IBM Cloud, AWS, on-prem
> via OpenShift — same APIs across all. The architecture is built for
> portability and you can verify each of those claims yourself."

### Lead pillar
**Whichever the customer is evaluating** — but bring the architecture
diagram.

### Discovery questions to ask
1. "Which open standards matter most to your architecture — Iceberg, Unity, OpenLineage, OpenTelemetry, Apache Polaris?"
2. "What's your strategy for vendor lock-in? Hard line on something specific?"
3. "What's the reference architecture pattern you're trying to validate or replace?"

### Questions to expect
1. "Can I take my Iceberg files out at any time?" → Yes, they're on your object storage in open format.
2. "Why MDS over a pure Iceberg REST catalog?" → MDS adds account-scoping, governance hooks, multi-engine atomic commits, and speaks both REST and Unity. You can still consume it as standard Iceberg REST.
3. "Catalog interop — do you do Apache Polaris?" → On roadmap; today MDS is Iceberg REST + Unity Catalog API compatible (the two most-adopted specs).

---

## 6. Line-of-Business leader (CMO / Head of Risk / Head of Operations / etc.)

### KPIs
- Their LOB business outcome (revenue, fraud rate, customer churn, NPS, etc.)
- Time-to-launch for new initiatives
- Cross-functional dependency on IT/data

### What wakes them up at 2am
- A market opportunity they're missing because data isn't fast enough
- A competitor with better real-time capabilities
- Internal data requests that take months

### 60-second pitch (tune to their function)

**For Marketing/CMO**:
> "Real-time customer 360 — every event from your website, app,
> campaigns, and CRM flowing through Confluent, materialized as Iceberg
> tables via Tableflow, queryable from watsonx.data, with AI agents
> built on watsonx.ai recommending the next-best-action. End-to-end
> from one vendor."

**For Risk / Fraud**:
> "Real-time transaction streams via Confluent → governed Iceberg
> tables → watsonx.ai fraud models. End-to-end audit trail through
> watsonx.data intelligence so every fraud decision is explainable.
> Sub-second response times."

**For Operations / Supply Chain**:
> "IoT sensor streams + ERP events through Confluent → Iceberg →
> watsonx.ai predictive maintenance + supply-chain optimization. Hybrid
> deployment so factory-floor data can stay on-prem while analytics
> runs in cloud."

### Lead pillar
**Streaming + AI** are usually the LOB hooks.

### Discovery questions to ask
1. "What's the business outcome your team is measured on this year, and where's the data dependency on it?"
2. "What real-time decision do you make today that you wish was faster or smarter?"
3. "If you could ask one question and get the answer in seconds vs days, what would it be?"

### Questions to expect
1. "Will my team actually use this?" → Demo the natural-language interfaces (Data Intelligence Agent, pipeline assistant) and the data product marketplace.
2. "What's an example from my industry?" → Use the industry use-case lists in `01-04-*.md` and the customer reference library.
3. "How fast can we see results?" → 90-day pilot with measurable LOB metric (fraud, conversion, etc.).

---

## Multi-persona meeting orchestration

For a typical 60-min cross-functional meeting:

| Time | Topic | Lead |
|---|---|---|
| 0–5 | Intros + recap of prior conversations | You |
| 5–15 | Business outcomes — frame the conversation in LOB language | LOB leader |
| 15–25 | Architecture target state | Architect / CTO |
| 25–40 | Demo (15 min — `cross-portfolio-story.md` flow) | You + SE |
| 40–50 | ROI / TCO model overview | CFO |
| 50–55 | Implementation + pilot plan | Engineering VP / your AE |
| 55–60 | Next steps + sponsor commitment | CDO |

If you have all 6 personas in the room, lead with the LOB outcome (it
keeps the conversation grounded) and close with the CDO commit (they
own the strategic direction).

---

## Persona-to-pillar quick reference

| If you're meeting with… | Lead pillar | Backup pillars |
|---|---|---|
| CDO | Intelligence | Cross-portfolio story |
| CIO/CTO | Cross-portfolio | Intelligence (gov), Lakehouse (cost) |
| CFO | Lakehouse (TCO) | Integration (consolidation) |
| VP Data Engineering | Integration | Lakehouse |
| Chief Architect | Whichever they're evaluating; bring all 4 | — |
| LOB leader | Streaming + AI use case | Lakehouse + Intelligence (foundation) |
| Data Scientist | Lakehouse (Milvus) + AI | Intelligence (governance) |
| Compliance / Risk | Intelligence | Lakehouse (CPG enforcement) |
| Mainframe / IBM Z customer | Streaming (Confluent + Z) | Cross-portfolio |
# Southeast Territory Plan — NC, SC, KY, TN, GA, AL

The JD assigns the Carolinas, Kentucky, Tennessee, Georgia, and Alabama
across all industries. This doc is a **research framework + named-account
starting point**, not a fabricated install-base database. Validate
specifics in Salesforce on day one.

## How to use this doc

1. Use §1 (territory snapshot) to brief yourself + leadership on
   what's economically distinctive about the Southeast.
2. Use §2 (state-by-state HQ map) to seed your top-20 account list with
   real Fortune 1000 HQs. *Then enrich each with install-base intel from
   Salesforce.*
3. Use §3 (industry plays) to align which IBM sales play best fits each
   vertical concentration in your territory.
4. Use §4 (territory plan template) to draft your 30/60/90.
5. Use §5 (account research checklist) before every first call.

## 1. Territory snapshot

**Six states, ~38M people, 4 of the top-10 US metro economies for
corporate HQs.** Major economic concentrations:

- **Banking & FSI**: Charlotte NC (Bank of America, Truist, Wells Fargo
  East Coast hub), Atlanta GA (SunTrust legacy, "Transaction Alley" —
  Atlanta processes ~70% of US payments), Birmingham AL (Regions
  Financial), Louisville KY (Humana, life insurers), Columbus GA (Aflac,
  Synovus).
- **Healthcare**: Nashville TN (HCA Healthcare, Vanderbilt, Community
  Health Systems), Louisville KY (Humana, Norton Healthcare), Atlanta GA
  (CDC, Emory, Piedmont, Northside), Birmingham AL (UAB Medicine), the
  Carolinas (Atrium, Novant, Duke Health, UNC Health).
- **Logistics & retail**: Atlanta GA (UPS HQ, Home Depot HQ, Delta hub,
  Norfolk Southern HQ since 2021), Memphis TN (FedEx HQ, AutoZone HQ,
  International Paper HQ), Wilkesboro NC (Lowe's HQ), Goodlettsville TN
  (Dollar General HQ).
- **Manufacturing — automotive**: Spartanburg SC (BMW US), Charleston SC
  (Mercedes-Benz Vans, Volvo Cars NA), Tuscaloosa AL (Mercedes-Benz US
  Manufacturing), Montgomery AL (Hyundai), Lincoln AL (Honda), Toyota
  Manufacturing Kentucky (Georgetown KY — Toyota's largest plant
  globally), Nissan (Smyrna TN), GM (Spring Hill TN), Volkswagen
  (Chattanooga TN), Mazda-Toyota (Huntsville AL).
- **Aerospace & defense**: Charleston SC (Boeing 787 production),
  Huntsville AL (Redstone Arsenal, NASA Marshall, defense contractors),
  Marietta GA (Lockheed Martin F-35 production).
- **Energy & utilities**: Duke Energy (Charlotte NC), Southern Company
  (Atlanta GA), TVA (Knoxville TN), AEP, Alabama Power, Florida Power
  (border).
- **Tech**: Research Triangle (Raleigh-Durham-Chapel Hill NC) — SAS
  Institute HQ (Cary), Red Hat HQ (Raleigh — now IBM-owned), Cisco
  Triangle hub, IBM RTP, plus the NC State / Duke / UNC research
  ecosystem. Atlanta GA — Microsoft, NCR, Equifax, MailChimp/Intuit.
- **Bourbon & beverage**: Louisville KY (Brown-Forman, Heaven Hill, plus
  the Bourbon Trail), Coca-Cola (Atlanta GA).
- **Public sector**: Six state governments + major federal installations
  (Fort Bragg, Camp Lejeune, Marine Corps Air Station Beaufort, Fort
  Stewart, Robins AFB, Maxwell-Gunter AFB, Redstone Arsenal).

## 2. Top-30 named-account starting list

This is a **research starting point**. Real Fortune 1000 HQs in the
territory, organized by state. For each, fill in: current IBM relationship,
current competitive footprint (Snowflake/Databricks/Informatica/etc.),
contract renewal timing, executive sponsor — none of which are listed
here because they require Salesforce + your AE conversations to validate.

### North Carolina

| Company | HQ city | Industry | Why they're a target |
|---|---|---|---|
| **Bank of America** | Charlotte | FSI | Mega-deal potential; longtime IBM mainframe + cloud relationship; active AI initiatives |
| **Truist Financial** | Charlotte | FSI | Result of 2019 BB&T + SunTrust merger; data integration nightmare = consolidation play |
| **Lowe's** | Mooresville | Retail | Customer 360, supply chain real-time; Confluent + Tableflow fit |
| **Duke Energy** | Charlotte | Utility | Grid modernization, IoT, real-time + regulatory |
| **Honeywell** | Charlotte (HQ relocated from NJ) | Conglomerate | Multi-LOB, manufacturing IoT |
| **Lab Corp** | Burlington | Healthcare | Lab data at scale, governance, AI use cases |
| **Atrium Health / Novant** | Charlotte / Winston-Salem | Healthcare | Patient 360, regulatory |
| **Hanesbrands** | Winston-Salem | Consumer goods | Supply chain modernization |
| **Coca-Cola Consolidated** | Charlotte | Bottling | Distribution + logistics analytics |
| **VF Corporation** | Greensboro | Apparel | Brand portfolio analytics; commerce data |
| **Quintiles (IQVIA)** | Durham | Healthcare CRO | Clinical trial data; regulatory; AI |
| **Red Hat** | Raleigh | Tech (IBM-owned) | Internal IBM expansion; OpenShift co-sell |
| **SAS Institute** | Cary | Tech / analytics | Coopetition; possible joint plays in regulated industries |

### South Carolina

| Company | HQ city | Industry | Why they're a target |
|---|---|---|---|
| **BMW US Manufacturing** | Spartanburg | Auto | Largest BMW plant globally; IoT, predictive maintenance, supply chain |
| **Boeing South Carolina** | North Charleston | Aerospace | 787 production; real-time manufacturing analytics |
| **Volvo Cars NA** | Ridgeville | Auto | Manufacturing data; supply chain |
| **Michelin North America** | Greenville | Manufacturing | Tire IoT; manufacturing analytics |
| **Sonoco Products** | Hartsville | Packaging | Supply chain |
| **Mohawk Industries** | Calhoun GA (also SC operations) | Flooring | Cross-border, manufacturing analytics |
| **Blue Cross Blue Shield SC** | Columbia | Healthcare payer | Member 360, regulatory, AI |

### Tennessee

| Company | HQ city | Industry | Why they're a target |
|---|---|---|---|
| **FedEx** | Memphis | Logistics | Real-time tracking, IoT, AI; massive scale |
| **HCA Healthcare** | Nashville | Healthcare | Largest US for-profit hospital system; patient 360, regulatory, AI |
| **Eastman Chemical** | Kingsport | Chemicals | Manufacturing analytics, supply chain |
| **AutoZone** | Memphis | Retail | Customer 360, supply chain |
| **International Paper** | Memphis | Forestry/paper | Manufacturing IoT |
| **Dollar General** | Goodlettsville | Retail | Store operations, supply chain |
| **Nissan North America** | Franklin | Auto | Manufacturing + connected vehicle |
| **Bridgestone Americas** | Nashville | Tires | Manufacturing IoT, supply chain |
| **Community Health Systems** | Franklin | Healthcare | Hospital system; regulatory + AI |
| **Volkswagen of America** (manufacturing) | Chattanooga | Auto | EV expansion, manufacturing IoT |

### Georgia

| Company | HQ city | Industry | Why they're a target |
|---|---|---|---|
| **Home Depot** | Atlanta | Retail | Massive scale; Customer 360; AI for assortment + supply chain; existing IBM relationship |
| **United Parcel Service (UPS)** | Atlanta | Logistics | Real-time package events; IoT; AI |
| **Delta Air Lines** | Atlanta | Airline | Operations, revenue management, customer 360 |
| **Coca-Cola** | Atlanta | Beverage | Brand portfolio, supply chain, marketing analytics |
| **Southern Company** | Atlanta | Utility | Grid modernization, IoT, regulatory |
| **Equifax** | Atlanta | FSI / data | Data is the product; AI for credit; post-2017 governance investments |
| **Aflac** | Columbus | Insurance | Claims, customer 360, AI |
| **Norfolk Southern** | Atlanta (relocated 2021) | Rail | IoT, predictive maintenance, real-time logistics |
| **Intercontinental Exchange (ICE)** | Atlanta | Financial markets | Real-time trading data |
| **NCR** | Atlanta (relocated from Dayton) | Tech | Payments, retail tech |
| **Global Payments** | Atlanta | Payments | Real-time fraud, customer 360 |
| **Synovus Financial** | Columbus | FSI | Regional bank; customer 360 |
| **Mohawk Industries** | Calhoun | Flooring | Supply chain, manufacturing |
| **Genuine Parts** | Atlanta | Distribution | Inventory, supply chain |
| **Mercedes-Benz USA** | Atlanta (Sandy Springs) | Auto (NA HQ) | Customer 360, connected vehicle |
| **Lockheed Martin Aeronautics** | Marietta | Defense | F-35 production; data residency requirements |

### Alabama

| Company | HQ city | Industry | Why they're a target |
|---|---|---|---|
| **Regions Financial** | Birmingham | FSI | Regional bank; customer 360, fraud |
| **Protective Life** | Birmingham | Insurance | Underwriting, customer 360 |
| **Vulcan Materials** | Birmingham | Aggregates / construction | Supply chain, IoT for quarry ops |
| **Mercedes-Benz US Manufacturing** | Tuscaloosa | Auto | Manufacturing analytics |
| **Honda Manufacturing of Alabama** | Lincoln | Auto | Manufacturing IoT |
| **Hyundai Motor Manufacturing Alabama** | Montgomery | Auto | Manufacturing IoT, supply chain |
| **Mazda-Toyota Manufacturing** | Huntsville | Auto | New EV/hybrid plant; greenfield data architecture |
| **Boeing / Lockheed / Defense contractors** | Huntsville | Defense | Redstone Arsenal cluster; data residency |
| **University of Alabama at Birmingham (UAB) Health** | Birmingham | Healthcare | Academic medical center |
| **Encompass Health** | Birmingham | Healthcare | Post-acute care |
| **Books-A-Million / Saks (legacy)** | Birmingham | Retail | Customer 360 |
| **Alabama Power / Southern Company subsidiary** | Birmingham | Utility | Grid, IoT |

### Kentucky

| Company | HQ city | Industry | Why they're a target |
|---|---|---|---|
| **Humana** | Louisville | Healthcare payer | Major IBM partnership (announced); AI for member experience; multi-pillar fit |
| **Yum! Brands** | Louisville | QSR / restaurants | KFC, Taco Bell, Pizza Hut — customer 360, real-time ops |
| **Brown-Forman** | Louisville | Beverage / spirits | Brand analytics; supply chain |
| **Lexmark International** | Lexington | Tech (printing) | Industrial IoT, supply chain |
| **Toyota Motor Manufacturing Kentucky** | Georgetown | Auto | Largest Toyota plant globally |
| **Ford Louisville Assembly** | Louisville | Auto | F-Series + EV transition |
| **Norton Healthcare** | Louisville | Healthcare | Health system; patient 360 |
| **University of Kentucky / UofL Health** | Lexington / Louisville | Healthcare | Academic medical centers |
| **LG&E and KU Energy** | Louisville | Utility | Grid modernization |
| **Kindred Healthcare** | Louisville | Post-acute | Healthcare data |

## 3. Industry-play matrix for the Southeast

Map of which **IBM sales play** (Lakehouse / Intelligence / Integration /
Streaming) fits which **industry concentration** in the territory.

### Financial Services (Charlotte, Atlanta, Birmingham, Louisville)

| Pain | Pillar | Lead pitch |
|---|---|---|
| Real-time fraud detection | **Streaming** (Confluent + watsonx.ai) + Lakehouse | "IBM-owned Confluent + Tableflow + watsonx.ai fraud agents — real-time auditable fraud detection sub-second" |
| Customer 360 across LOBs | **Lakehouse** + Integration + Intelligence | "Federated query across LOB silos via Presto, governed via watsonx.data intelligence" |
| Regulatory / model risk (Fed SR 11-7, CCAR) | **Intelligence** (AI lineage, factsheets) | "Three Gartner MQ Leader; AI lineage from data → model → policy; auditable for SR 11-7" |
| Mainframe modernization | **Streaming** (Confluent + Kafka SDK for Z + Data Gate) | "Only IBM does mainframe + cloud + AI end-to-end with one vendor" |

**Top-priority FSI accounts**: Bank of America, Truist, Humana, Aflac,
Regions Financial, Synovus, Equifax, Global Payments, Capital Group
(Charlotte), Wells Fargo East Coast hub (Charlotte).

### Healthcare (Nashville, Louisville, Atlanta, Birmingham, RTP)

| Pain | Pillar | Lead pitch |
|---|---|---|
| Patient 360 across EHR/claims/operational | **Lakehouse** + Integration | "Federated query + Iceberg on COS; HIPAA-compliant" |
| Clinical AI / RAG over guidelines | **Lakehouse** (Milvus) + watsonx.ai | "Vector + governed Iceberg + Granite for clinical decision support" |
| HIPAA / state privacy governance | **Intelligence** | "In-engine column masking, AI lineage for clinical models, Knowledge Accelerators for healthcare" |
| Real-time clinical alerts | **Streaming** (Confluent → watsonx.ai agents) | "Sub-second event-driven clinical interventions" |

**Top-priority healthcare accounts**: HCA Healthcare, Humana, Community
Health Systems, Atrium Health, Novant, Duke Health, UNC Health, Vanderbilt,
UAB Medicine, Norton Healthcare, IQVIA, LabCorp, Emory.

### Manufacturing / Automotive (Greenville, Spartanburg, Tuscaloosa,
Huntsville, Smyrna, Georgetown, Chattanooga)

| Pain | Pillar | Lead pitch |
|---|---|---|
| Manufacturing IoT / predictive maintenance | **Streaming** + Lakehouse | "Confluent for sensor streams → Iceberg → watsonx.ai predictive models" |
| Supply chain visibility | **Lakehouse** + Integration + Streaming | "Real-time supply chain on a governed Iceberg lakehouse" |
| Quality / yield analytics | **Lakehouse** + AI | "Multi-engine: Presto for SQL, Spark for ML on the same data" |
| Connected vehicle data | **Streaming** + Lakehouse | "High-volume vehicle telemetry via Confluent; analytics on Iceberg" |

**Top-priority manufacturing accounts**: BMW Spartanburg, Boeing
Charleston, Mercedes-Benz Tuscaloosa, Hyundai Montgomery, Honda
Lincoln, Mazda-Toyota Huntsville, Nissan Smyrna, GM Spring Hill, VW
Chattanooga, Toyota Georgetown, Michelin Greenville, Bridgestone Nashville.

### Logistics & Retail (Atlanta, Memphis, Mooresville, Wilkesboro,
Goodlettsville)

| Pain | Pillar | Lead pitch |
|---|---|---|
| Real-time tracking / customer events | **Streaming** + Lakehouse | "Every package, every customer event as a Tableflow Iceberg table" |
| Supply chain optimization | **Lakehouse** + Integration | "Federated query across WMS/ERP/3PL via Presto" |
| Customer 360 + personalization | **Lakehouse** (Milvus) + AI | "Vector + governed + governed AI agents" |
| Store ops / shrink / inventory | **Lakehouse** + Streaming | "Real-time POS + inventory on Iceberg" |

**Top-priority logistics/retail accounts**: FedEx, UPS, Home Depot,
Lowe's, AutoZone, Dollar General, Delta Air Lines, Genuine Parts,
Norfolk Southern, Saia, Mohawk Industries.

### Public Sector

| Pain | Pillar | Lead pitch |
|---|---|---|
| Citizen services modernization | **Lakehouse** + Integration + AI | "Federated query across legacy systems without re-platform" |
| Fraud / improper payments (state Medicaid, unemployment) | **Streaming** + AI | "Real-time fraud agents on governed data" |
| Mainframe + cloud modernization | **Streaming** (Z integration) | "IBM Z + Confluent — no rip-and-replace" |
| FedRAMP / state compliance | **Intelligence** | "AI lineage + auditable governance" |

**Top-priority public sector**: State governments × 6 (NC, SC, GA, TN,
KY, AL), Department of Defense installations in territory (Bragg, Lejeune,
Stewart, Robins, Maxwell, Redstone), state Medicaid agencies, state
universities and university health systems.

## 4. Territory plan template

Use this scaffold for your 30/60/90.

### Tier 1 — "Top 10" named accounts (10 accounts)

For each:
- Existing IBM relationship (yes/no/depth)
- Existing competitive footprint (Snowflake / Databricks / Confluent /
  Informatica / Collibra / etc.) and renewal timing
- Executive sponsor candidate (CDO/CIO/CTO/CFO)
- Current pain hypothesis (mapped to a pillar)
- 2026 lead sales play
- Year-1 ACV target
- Cadence: at least 1 executive touch / quarter, 1 customer visit /
  quarter

### Tier 2 — "Top 50" account universe (40 more accounts)

For each:
- Industry, HQ city
- Existing IBM presence (light/medium/heavy)
- Sales play hypothesis (1 of 4)
- Coverage motion (named AE vs partner-led vs marketing-led)
- Annual target: 1 meeting / quarter minimum

### Tier 3 — Mid-market / partner-led

- High volume, partner-led + marketing-led motion
- Use channel partners + IBM Business Partners with regional presence
- Templated pitch by industry vertical

### Pipeline targets (placeholder — set with manager)

- Year-1 ARR quota: $X
- Pipeline coverage required at start of each quarter: 3.5× quota
- Average deal size: $Y
- Average sales cycle: ~9 months for enterprise multi-pillar

### Cadence

- Monday: pipeline review + week plan
- Tuesday–Thursday: customer-facing (60% travel = ~3 days/week on the
  road)
- Friday: SFDC hygiene, manager 1:1, learning + cert work
- Weekly: AE/SE/VA syncs
- Monthly: territory deep dive with manager
- Quarterly: territory plan refresh with leadership

## 5. Account research checklist

Run this before every first meeting:

- [ ] Latest 10-K / annual report (read the "Risks" and "Tech" sections)
- [ ] Recent earnings call transcript (mention of AI / data / digital)
- [ ] Latest tech press releases / partnerships
- [ ] LinkedIn search: who from this company has IBM / Snowflake /
  Databricks / Confluent in their title or recent posts
- [ ] Salesforce account view: existing IBM contracts, open opps,
  prior engagements
- [ ] IBM customer reference library: do we have a relevant story?
- [ ] Confluent customer references (now IBM-owned): do they have a Kafka
  footprint?
- [ ] Gartner client portal: any analyst engagements with this customer?
- [ ] Industry peers: who in their industry is a public IBM reference?

## 6. Travel logistics

The JD says up to 60% travel. Practical implications:

- **Home base ideally in Charlotte, Atlanta, or Nashville** — these are
  the three biggest economic centers in the territory and have the most
  Fortune 1000 HQs.
- **Drive-time considerations** — most of the territory is reachable by
  car from any of those three. Atlanta → Birmingham 2.5h; Atlanta →
  Charlotte 4h; Atlanta → Nashville 4h; Nashville → Louisville 3h;
  Charlotte → Raleigh 2.5h.
- **Flight hubs** — ATL (Delta), CLT (American), BNA (mixed). All three
  have direct flights to NYC, SFO, Austin (IBM offices), and West Coast.
- **Per the JD**: 60% travel ≈ 12 days per month outside home base.

## 7. Quarterly business review structure (recommend)

Suggested QBR for territory:

- Tier 1 account review: status, sponsor, deal stage, blockers (10 min × 10 accounts = 100 min)
- Pipeline coverage by sales play (15 min)
- Win/loss review (15 min)
- Cross-portfolio mix in pipeline (10 min)
- Value Assessment volume + outcomes (10 min)
- Strategic asks of leadership (10 min)

## 8. Where to validate everything in this doc

The accounts listed are based on public Fortune 1000 / Fortune 500
rankings and publicly-disclosed HQ locations. Validate in Salesforce:

- Active IBM contracts and renewal dates
- Sales play coverage already in motion
- Existing executive relationships
- Open opportunities

If Salesforce doesn't have a clean territory view, ask your manager for
the territory transition packet (which IBM provides at onboarding).
# Certification Path — Level 3 Product Expertise

The JD says: **"Achieve and maintain Level 3 minimum product expertise
across watsonx.data, watsonx.data intelligence, watsonx.data integration,
and Confluent."**

This doc gives you the **exact certification map** to get there in 90 days.

## How IBM structures sales/technical expertise

| Level | Audience | Format | Typical effort |
|---|---|---|---|
| **Level 1 — Foundation** | Anyone (employees, partners, customers) | IBM Training "Sales Foundation" badge courses, 8–16 hours each | A few weeks |
| **Level 2 — Professional** | IBM sellers, BPs, SEs | "Sales Mastery" / "Technical Sales Mastery" exams + applied work | A few months |
| **Level 3 — Expert / SME** | Field SMEs, top sellers | Demonstrated revenue + customer-facing track record + multiple Level-2 badges across portfolio + (often) IBM internal Mastery review | 6–12 months sustained |

**Level 3 is not a single exam**. It's a combination of:

1. **Multiple Sales Foundation badges** across the 4 pillars.
2. **Sales Mastery exam** for at least the primary product (watsonx.data).
3. **Demonstrated revenue + value-assessment delivery** in territory.
4. **(Internal)** IBM Sales Mastery / SME nomination by leadership.

Bottom line: you can't shortcut Level 3 — but you can hit the
formal-cert milestones in 90 days and the demonstrated-revenue piece
follows naturally as you sell.

## The 90-day cert plan

### Days 1–30: Sales Foundation (Level 1) — all four pillars

These are open to IBMers and IBM Business Partners. Some are also open
to customers. Each is **no cost** and ~8–16 hours.

| Badge | URL pattern | Effort |
|---|---|---|
| **watsonx.data Sales Foundation** | `ibm.com/training/badge/watsonx-data-sales-foundation` | ~8h |
| **watsonx.data integration ETL and ELT Sales Foundation** | `ibm.com/training/badge/watsonx-data-integration-etl-and-elt-sales-foundati` | ~16h |
| **watsonx.data intelligence Sales Foundation** (formerly IBM Knowledge Catalog Sales Foundation) | `ibm.com/training/badge/watsonx-data-intelligence-sales-foundation` | ~12h |
| **watsonx.ai Data Preparation Sales Foundation** (course SRU0103) | `ibm.com/training/course/watsonxai-data-preparation-sales-foundation-SRU0103` | ~16h |
| **Hybrid Data Management Sales Foundation** | `ibm.com/training/badge/hybrid-data-management-sales-foundation` | ~8h |
| **Confluent fundamentals** (now IBM-owned; check internal IBM Training portal for the consolidated track) | `ibm.com/training` — search "Confluent" | ~10h |

**Confirm URLs day-of**: IBM training URLs change as products rebrand;
use `ibm.com/training` and search by current product name.

Output: 5–6 Credly badges in your wallet. These are public and shareable
on LinkedIn — also useful for SDR/AE credibility.

### Days 31–60: Sales Mastery (Level 2) — primary + adjacent

Sales Mastery is the next tier. Format is typically a proctored exam +
some applied work.

| Mastery | Required for this role? | Notes |
|---|---|---|
| **IBM watsonx.data Sales Mastery** | **YES** (primary pillar) | Covers architecture, competitive positioning, pricing, value selling |
| **IBM watsonx.data intelligence Sales Mastery** | YES — if available | Otherwise rely on the Foundation badge + customer wins |
| **IBM watsonx.data integration Sales Mastery** | YES — if available | DataStage Mastery exists historically; new unified version expected |
| **Confluent sales certification** | YES — post-acquisition | IBM and Confluent are unifying enablement; check internal portal |

If a Mastery exam isn't yet available for a rebrand (e.g., very new
products), the Foundation badge + Sales Mastery for the parent product
(e.g., the old IBM Knowledge Catalog Mastery) satisfies the spirit.

### Days 61–90: Technical Sales Mastery + adjacent + internal nomination

**Technical Sales Mastery** is a deeper exam, typically requires lab work
and architecture-design questions. Even though this role is sales (not
SE), the JD demands SME-level competence — and Technical Sales Mastery
unambiguously signals it.

| Cert | Why bother |
|---|---|
| **IBM watsonx.data Technical Sales Mastery** | Validates you can hold technical architecture conversations without an SE in the room |
| **Cloud foundation cert (any major)** | AWS Cloud Practitioner, Azure Fundamentals, or GCP Cloud Digital Leader — shows multi-cloud literacy |
| **Apache Kafka / Confluent fundamentals** | Confluent Certified Developer or Administrator — credibility on the streaming pillar |
| **Iceberg deep-dive (informal)** | No formal cert exists yet; the Apache Iceberg docs + a hands-on lab serve the purpose |

**Internal nomination for Level 3 SME** typically requires:

- All four Sales Foundation badges + the primary Sales Mastery.
- Evidence of customer-facing delivery: 2+ value assessments led, 2+
  closed wins involving 2+ pillars, references from AEs/SEs in territory.
- Manager + skip-level recommendation.
- Sometimes a panel review or product GM endorsement.

Ask your manager about the exact internal Level 3 nomination process
when you start.

## Adjacent certs that materially help

The JD lists "Technical certifications in relevant data or cloud
platforms" as preferred. Beyond IBM's own ladder, these move the needle:

### Cloud platform certs

| Cert | Why useful |
|---|---|
| **AWS Certified Cloud Practitioner** (CLF-C02) | Free voucher events common; validates basic AWS literacy. Critical because watsonx.data runs on AWS and many prospects are AWS-anchored. |
| **AWS Certified Solutions Architect — Associate** | Higher signal; more credible in technical conversations. |
| **Microsoft Azure Fundamentals** (AZ-900) | Useful for Azure-anchored prospects. |
| **Google Cloud Digital Leader** | Lightest of the three; quick credential. |
| **AWS Data Engineer Associate** (DEA-C01) | Strong overlap with lakehouse + integration conversations. |

### Confluent / Kafka certs

| Cert | Why useful |
|---|---|
| **Confluent Certified Developer (CCDAK)** | Validates Kafka API + Streams competence — table-stakes for Confluent pillar |
| **Confluent Certified Administrator (CCAAK)** | More for ops; useful if you're talking to platform teams |
| **Confluent Certified for Apache Flink** | Helpful for stream-processing conversations |

### Competitive product certs (yes, these help)

Some of the best SMEs hold competitive certs because they understand the
alternatives in depth. Optional but high-signal:

| Cert | Why useful |
|---|---|
| **Databricks Certified Associate Developer (Apache Spark)** | Lets you have credible Databricks conversations |
| **SnowPro Core Certification** | Same — credible Snowflake conversations |
| **Informatica Cloud Application Integration / IDMC certs** | Useful for Informatica displacement deals |

### Industry certs

| Cert | Why useful |
|---|---|
| **Certified Information Privacy Professional (CIPP/US or CIPP/E)** | Strong for healthcare, FSI, public-sector deals where compliance is the wedge |
| **HIPAA Awareness** (various providers) | Strong for the Nashville / Louisville healthcare concentration |
| **PCI-DSS familiarity** | Strong for payments-heavy Atlanta accounts (Global Payments, ICE, NCR) |

### Sales methodology certs

| Cert | Why useful |
|---|---|
| **MEDDIC/MEDDPICC certification** | Industry-standard qualification methodology; many IBM teams use it |
| **Challenger Sale certification** | Approach matches IBM's "teach-tailor-take control" enterprise motion |
| **Force Management** | Common in enterprise software |

## Continuing-education cadence

The portfolio moves quarterly. Maintain currency:

- **Quarterly**: re-read the IBM "What's New" page for each pillar (links
  in each `0X-*.md` doc).
- **Monthly**: check the IBM Training portal for new badge releases.
- **Each major release** (watsonx.data 2.4, 3.0, etc.): re-watch the
  product launch videos within 30 days.
- **Each major analyst report** (Gartner MQ, Forrester Wave): read the
  full report when released; update your competitive talking points.
- **After each lost deal**: log the loss reason in `../lessons-learned.md`
  (or your equivalent CRM field) so the team learns from it.

## How to display credentials

Two channels:

1. **Credly badges** — auto-populated from IBM Training; LinkedIn-ready;
   share visibly. Multiple badges signal serious commitment.
2. **Internal IBM directory** — your IBM employee profile lists current
   Mastery levels. AEs check this when forming pursuit teams.

Don't overshare; one tasteful LinkedIn post per major milestone (Level 2
Mastery, Level 3 SME nomination) is right. Burying recruiters in cert
spam reads poorly.

## A realistic 90-day attainment forecast

If you start the role on day 1 with no prior IBM badges:

- **Day 30**: 4 Sales Foundation badges across all 4 pillars + 1 Confluent
  fundamental.
- **Day 60**: IBM watsonx.data Sales Mastery passed + first value
  assessment co-delivered.
- **Day 90**: IBM watsonx.data Technical Sales Mastery passed + 1
  closed multi-pillar pilot in territory + first AWS or Confluent
  cloud-platform cert.

That's a credible Level-3-track posture inside the first quarter.
Manager-led Level 3 SME nomination typically lands in months 9–12 once
you've demonstrated territory revenue + cross-pillar wins.

## Don't waste cycles on

- **Vendor certs for vendors you'll never compete with** in this
  territory (e.g., Oracle Autonomous, IBM Cloud niche services).
- **Generic "AI for sales" certificates** that have no IBM signal.
- **Sales bootcamps that aren't methodology-grade** (avoid the
  "complete-this-Udemy-course" filler).

## Day-one action

Before your first day, do this:

1. Create a free **IBM Cloud account** (cloud.ibm.com → Register).
2. Visit `ibm.com/training` and create your IBM Training profile.
3. Connect your Credly account so badges flow there automatically.
4. Enroll in **watsonx.data Sales Foundation** (highest priority) and
   block 8 hours over your first week.
5. Visit `developer.ibm.com/watsonx` and watch the product overview
   videos for each pillar (~15 min each).
6. Search the IBM internal portal for the **2026 Americas Data Platform
   sales play kits** (4 plays — Lakehouse, Intelligence, Integration,
   Streaming).

Onboarding accelerator: bring printed copies of your first 4 Foundation
badges + a draft territory plan (from `southeast-territory.md`) to your
first week. Few new SMEs do this; it signals seriousness.

## Maintaining maintenance

Once you have Level 3:

- IBM may require re-validation as products rebrand (the 2025 watsonx
  rebrands are a recent example).
- Confluent enablement is being integrated into IBM Training; expect
  Confluent's existing certs to be honored but new IBM-Confluent unified
  tracks to emerge in 2026.
- The Americas sales plays refresh roughly every 1–2 quarters — re-train
  on the new play kits each refresh.
# Interview Prep — Product Sales SME, Data Platform

How to use this doc:

1. Read the **required-experience checklist** in §1 — map your own
   resume to each line item before the interview.
2. Pre-write your **STAR stories** (§2) — at least one per required
   competency. Use the templates verbatim; fill in your real numbers.
3. Drill the **most-likely interview questions** in §3 — rehearse out
   loud, not just in your head.
4. Use the **questions-to-ask-them** list in §4 — interviews are
   two-way; the questions you ask are evaluated too.
5. Read the **anti-patterns** in §5 — these are the avoidable
   self-inflicted wounds.

## 1. Required-experience checklist (from the JD)

Map your resume bullets to each line. If a row is empty, build a STAR
story to close the gap.

| JD requirement | Your evidence (fill in) |
|---|---|
| 5+ years enterprise software sales / technical sales / SE | |
| Demonstrated ability to own and close complex, multi-product enterprise transactions | |
| Track record of meeting/exceeding quota | |
| Mid-market AND enterprise selling across multiple industries | |
| Engaging both technical (DEs, architects, CTOs) AND business stakeholders (CDOs, CFOs, LOB leaders) | |
| Willingness to travel 60% in the Southeast | |
| Watsonx.data fluency (open hybrid lakehouse, multi-engine, Iceberg) | |
| Watsonx.data intelligence fluency (governance, lineage, quality, data products, Knowledge Accelerators) | |
| Watsonx.data integration fluency (DataStage, streaming, replication, observability, AI agents) | |
| Confluent fluency (Kafka, stream processing, schema registry, hybrid event arch) | |
| Cross-portfolio narrative | |
| Prior experience with IBM Data & AI products OR competitive platforms (Databricks, Snowflake, Informatica, Collibra, Cloudera) | |
| Lakehouse / governance / streaming architecture experience | |
| Technical certifications (any data/cloud platform) | |
| Regulated-industry familiarity (FSI, healthcare, public sector) | |
| Territory planning + Salesforce pipeline management | |

## 2. STAR story templates

The interviewer is testing for the same competencies your resume claims.
Pre-write 6–8 stories. Each story = 90–120 seconds spoken.

**STAR format**:
- **S**ituation: 1–2 sentences of context. Industry, account size, role, what was at stake.
- **T**ask: 1 sentence. What was your specific responsibility?
- **A**ction: 3–4 sentences. What did you do? Decisions, not steps. *Use "I", not "we".*
- **R**esult: 1–2 sentences with **a number and a timeframe**.

### Story 1: "Tell me about your biggest competitive displacement."

**Template**:
> Situation: At [company], the [territory account] was running [Snowflake / Databricks / Informatica / etc.] for [N years] with [$X annual spend]. Their contract was up in [Q/Y] and they were in the middle of an AI initiative that wasn't moving.
>
> Task: I owned the displacement opportunity end-to-end — discovery, value assessment, pilot, commercial close.
>
> Action: I led with [the pillar that mattered most]. Built the value assessment with [VA team / SE], modeled $[X]M TCO reduction over 3 years, and proved it in a [30-day / 60-day] pilot on [specific workload]. Handled the [biggest objection] by [specific tactic — bringing exec sponsor, custom benchmark, joint customer reference].
>
> Result: Closed [$X]M ACV in [month/year], net-new logo win, [N] product attach, [X]% above quota for the quarter.

**Tune the example to match the JD's named competitors**: Snowflake or
Databricks displacement is the strongest opener since both are explicitly
in the JD.

### Story 2: "Describe a complex, multi-product enterprise deal."

**Template**:
> Situation: [Customer] needed [business outcome — e.g., real-time fraud, AI-readiness, regulatory compliance] but their stack was fragmented across [N tools / vendors]. Procurement wanted to consolidate.
>
> Task: I owned the cross-portfolio motion. The deal touched [3+ products / pillars].
>
> Action: I built the integrated story around [outcome]. Orchestrated [N stakeholders] across [LOB / IT / finance / security]. Anchored the architecture in [specific pattern]. Used the [4-week / 8-week] value assessment to align all stakeholders on a shared TCO + roadmap. Sequenced the land-and-expand: [pillar 1] year 1, [pillar 2 + 3] year 2.
>
> Result: $[X]M total contract value, [N]-year commitment, [N] products attached, [Y]% net-new revenue from the account.

### Story 3: "Tell me about a deal that almost died — and what you did."

**Template**:
> Situation: [Late in cycle / right before close], [stakeholder] introduced a blocker: [pricing / competitive bid / executive change / technical concern].
>
> Task: Save the deal in [N weeks] before quarter close.
>
> Action: I [diagnosed the real blocker — often not the stated one]. Brought in [exec sponsor / SE / VA team]. Re-anchored on [the outcome they actually cared about]. Negotiated [specific concession or restructure] that preserved [our margin / strategic value].
>
> Result: Closed [$X]M on [date]; the customer is now [reference / expanded / etc.].

This is a question they will ask. Resilience matters more than your
biggest win.

### Story 4: "Walk me through your territory plan."

**Template**:
> When I took over [prior territory], it had [characteristics — coverage gap, install base profile, etc.]. I segmented it three ways: [criterion 1, criterion 2, criterion 3]. Top-20 accounts got [coverage motion A]; the next tier got [motion B]; mid-market got [motion C].
>
> I built the pipeline plan around [N] sales plays aligned to portfolio strengths: [list]. Tracked everything in [Salesforce custom report / MEDDPICC / etc.]. Reviewed weekly with [my manager / SE / channel].
>
> Result: [X]% pipeline coverage entering [quarter], [Y]% close rate vs prior, [$Z]M closed against [quota].

### Story 5: "Describe a time you engaged both technical and business stakeholders."

**Template**:
> Situation: [Account] had a CTO who said [technical concern] and a CFO who said [economic concern]. They weren't aligned.
>
> Task: Build one narrative that satisfied both without diluting either.
>
> Action: With the CTO, I went deep on [architecture / open standards / lock-in risk]. With the CFO, I built the [3-year TCO model with sensitivity]. Brought them into a joint executive session where the SE walked the architecture and I walked the model. Made sure each got their question answered in their language.
>
> Result: Both signed off; deal closed [date], $[X]M.

### Story 6: "Tell me about a value assessment you led."

**Template**:
> Situation: [Account] was in active evaluation of [vendor X] vs [vendor Y] vs status quo. No agreed quantification.
>
> Task: Lead a [4-week] value assessment to align on the economic case.
>
> Action: Week 1, ran stakeholder interviews with [list]. Week 2, mapped target architecture to [3 specific pain points]. Week 3, built TCO model with [VA team], including [X cost levers, Y productivity levers, Z risk levers], sensitivity-tested across [scenarios]. Week 4, delivered the executive readout to [sponsor + 4 stakeholders].
>
> Result: Customer agreed to [$X]M pilot. Pilot succeeded against [N agreed success criteria]. Full close [Q/Y] for [$Y]M.

### Story 7: "Describe a deal in a regulated industry."

**Template**:
> Situation: At [FSI / healthcare / public sector] customer, the deal required [HIPAA / GDPR / SOC 2 / FedRAMP / state law] compliance. [Specific regulatory pain or audit context].
>
> Task: Sell a data-platform deal under that constraint.
>
> Action: I worked with [security / compliance / legal] alongside the data team. Demonstrated [in-engine policy enforcement / data-residency option / audit trail]. Built the proof points around [actual customer reference in their industry]. Anchored the contract terms on [specific compliance clauses].
>
> Result: Closed [$X]M; customer cited [compliance feature] as a deciding factor.

### Story 8: "Tell me about a time you missed a number."

**Template**:
> Situation: In [Q/Y] I missed quota by [X]% because [honest reason — large deal slipped, account churn, market shift].
>
> Task: Diagnose and rebuild.
>
> Action: I [forensic on the pipeline — what dies happened, when, why]. Identified [the pattern — too few deals, deals too late stage, single-threaded into one big bet]. Next quarter I [specific change — added top-of-funnel motion, diversified deal mix, accelerated qualification].
>
> Result: Recovered in [Q+1/Y] with [Y]% attainment; longer term [Z]% above plan over [N months].

Honest answers to this question score higher than "I've never missed."

## 3. Most-likely interview questions

These are the questions a competent IBM hiring manager will probably ask
for this role. Drill them.

### Opening / framing
1. "Walk me through your background and why you're interested in this role."
   - Land on: portfolio fluency, Southeast territory knowledge,
     complex multi-product deals, value-assessment experience.
2. "What do you know about IBM's Data Platform portfolio?"
   - Land on: the 4 pillars by name, Confluent acquisition, the
     cross-portfolio story, the 3 Gartner MQ Leader positions.
3. "Why IBM, why now?"
   - Land on: Confluent acquisition reshaping the streaming + lakehouse
     space, AI agent traction, IBM's hybrid story uniquely fits regulated
     industries in the Southeast.

### Product knowledge (Level-3 test)
4. "Pitch me watsonx.data in 60 seconds."
   - Use the exact pitch in `01-lakehouse.md`.
5. "Pitch me watsonx.data intelligence in 60 seconds."
   - Use `02-intelligence.md`. Lead with the 3 MQs.
6. "How does Confluent change IBM's competitive position?"
   - Tableflow → Iceberg → watsonx.data is the architectural unlock.
     IBM is now the only vendor with streaming + lakehouse + governance
     + AI under one roof.
7. "How do you sell against Snowflake?"
   - 3 angles: Iceberg-native (not bolt-on), 50% TCO on warm/cold tier
     (Forrester TEI), hybrid deployment, Confluent ownership.
8. "How do you sell against Databricks?"
   - Iceberg-first not Unity-locked; multi-engine billed appropriately;
     hybrid deploy; cheaper for warm data; IBM owns Confluent.
9. "Walk me through a customer journey across all 4 pillars."
   - Use the cross-portfolio motion 1 or 2 from `cross-portfolio-story.md`.

### Sales execution
10. "How would you build a territory plan for [NC/SC/KY/TN/GA/AL]?"
    - See `southeast-territory.md`. Three-tier segmentation, top-20 named
      accounts, install-base layer, displacement-target layer.
11. "What does your discovery process look like?"
    - 5 phases: (1) qualification by sales play, (2) stakeholder map,
      (3) pain-point discovery (use questions from each pillar doc),
      (4) value assessment scoping, (5) executive sponsor lock-in.
12. "How do you handle 'we already have Collibra / Snowflake / Informatica'?"
    - Land-alongside motion. Acknowledge what works. Find the
      cross-portfolio angle (e.g., add real-time + AI lineage where they
      lack it).
13. "What's your MEDDPICC / MEDDIC / MEDDPICCE practice?"
    - Be honest about your methodology. Show you systematize qualification.
14. "How do you forecast?"
    - Disciplined pipeline review, multi-stage commit / best-case / pipeline,
      weekly with manager, monthly with VP. Use Salesforce reports they
      mention in the JD.
15. "How would you partner with the Americas Value Assessment team?"
    - Quote the JD: "scale value assessment methodology across a growing
      number of engagements." Refer to the engagement model in
      `value-assessment.md`.

### Stakeholder management
16. "Tell me about an account where the CDO and CFO didn't agree."
    - Use Story 5 template.
17. "How do you build a champion?"
    - Internal coach, joint win, mutual success criteria. Make them
      look good internally.
18. "How do you handle an executive escalation?"
    - Listen, diagnose the real issue (usually not the stated one), get
      ahead of it with leadership, propose a concrete next step.

### Curveballs
19. "What do you think IBM's biggest gap is in the data platform market?"
    - Honest answer. Brand perception ("not cloud-native") is real but
      being aggressively rebutted with Confluent + watsonx releases.
      Naming evolution (IKC → watsonx.data intelligence; the renaming
      churn confuses some customers).
20. "If you could build one capability into the portfolio that doesn't
    exist today, what would it be?"
    - Show product thinking. Examples: a Snowflake / Databricks
      one-click migration tool; a unified pricing calculator across
      all 4 pillars; deeper PowerBI/Tableau integration for non-IBM BI;
      Apache Polaris compatibility.
21. "Where do you see the market in 3 years?"
    - Iceberg as table-format-commodity; AI agents as primary data
      consumer (not humans); real-time everywhere; consolidation
      around 3–4 mega-vendors.

### Closing
22. "Why should we hire you?"
    - 3 reasons, structured. Tie to JD pillars. End with energy and a
      clear ask.
23. "What questions do you have for us?"
    - See §4. Always have 4–5 prepared.

## 4. Questions to ask them

The interviewer is also evaluated on whether you ask good questions.
Pick 4–5 from this list, tuned to who's in the room.

### For the hiring manager (sales leadership)
1. "What's the territory's current ARR baseline, and what's the growth
   expectation in year 1?"
2. "How is the SME team organized vs the AEs? Where does the SME sit in
   the org chart?"
3. "What does success look like in the first 90 days?"
4. "Which of the four pillars currently has the most pipeline traction
   in this territory, and which is hardest to land?"
5. "How is the Confluent integration progressing organizationally —
   joint comp plans, shared targets, GTM motion?"
6. "What's the SME's relationship with the named account AE? Joint
   compensation? Pre-sales hand-offs?"

### For the executive sponsor
7. "What's IBM's investment thesis for the watsonx.data portfolio over
   the next 3 years?"
8. "How is the Americas team measuring success of the four sales plays?"
9. "What's the biggest competitive threat you're tracking?"

### For peers / SEs
10. "What's been the highest-impact deal pattern in this territory
    recently?"
11. "Which Americas resources should I prioritize relationships with —
    VA team, customer success, channel?"
12. "What's the technical hand-off model between SME and SE?"

### Cultural / role fit
13. "How does IBM support SMEs maintaining Level-3 expertise as the
    portfolio evolves?"
14. "What's the cadence and structure of QBRs?"

## 5. Anti-patterns

Avoid these. Each one is a fast-fail in an interview at this level.

| Anti-pattern | Why it's fatal | Fix |
|---|---|---|
| Mixing up product names (saying "IKC" instead of "watsonx.data intelligence") | Signals you haven't updated your knowledge since the May 2025 rebrand | Use current names; reference the rebrands as proof you're current |
| Trashing competitors | Signals immaturity; many IBM customers also run Snowflake/Databricks | Acknowledge what they do well, then position |
| Bragging about deal size without context | Doesn't prove you closed it; could be inherited or AE-driven | Always include the *what you specifically did* in actions |
| Saying "we" instead of "I" in stories | Hides your individual contribution | "I" for actions, "we" for results if accurate |
| Hand-wavy ROI claims ("50% savings") without source | Senior interviewers know all the public studies | Cite Forrester TEI, Gartner MQ, named customer, or say "in this customer's case" |
| Avoiding the missed-quota question | They'll ask; pretending you've never missed is worse than missing | Use Story 8 template |
| Not knowing the cross-portfolio story | The JD names it as required competency | Memorize the 1-sentence + diagram from `cross-portfolio-story.md` |
| Confusing watsonx.data integration's components | They contain DataStage, StreamSets, Databand, Data Replication, UDI — know what each does | See `03-integration.md` |
| Saying "Confluent partnership" | IBM *acquired* Confluent (March 2026). It's an IBM product now. | "Confluent, now part of IBM" |
| Asking about salary in the first interview | Signals priorities mismatch | Save for the offer conversation |
| Not asking questions at the end | Signals low engagement | Have 4–5 prepared per §4 |

## 6. Day-of logistics

- **Read this whole skill the morning of**, even if you've read it
  before. Re-prime.
- **Have 2 STAR stories per JD requirement** loaded — different stories
  for different angles.
- **Bring a printed territory map** of the Southeast with your top-10
  named accounts circled (research from `southeast-territory.md`).
- **Know one current customer story** in IBM's portfolio per industry
  (FSI, healthcare, manufacturing, retail, public sector) — search
  ibm.com/case-studies day-of for freshness.
- **Confirm whether the interview is panel or 1:1** so you can pace your
  stories accordingly. Panel: shorter, more declarative. 1:1: more depth,
  more dialogue.
- **End strong**: an explicit close. "Based on what we discussed, I'm
  even more excited about this role. What would you need to see in next
  steps to move forward?"

## 7. Sample full-interview flow (90 minutes)

| Time | Section | What you bring |
|---|---|---|
| 0–10 | Intros + your background | Story 1 (displacement) as the headliner |
| 10–25 | Product knowledge | 60-sec pitch per pillar; competitive frame |
| 25–45 | Sales execution / behavioral | Stories 2, 3, 5, 7 |
| 45–60 | Territory + execution plan | Walk through `southeast-territory.md` framework |
| 60–75 | Specific scenario / role-play | "Sell me watsonx.data" — use 01-lakehouse.md flow |
| 75–85 | Your questions for them | 4–5 from §4 |
| 85–90 | Close + next steps | Explicit close, ask for next step |

If you get to 90 minutes feeling like you covered all of this with
poise, you've nailed it.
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
# watsonx.ai — Foundation Models, Prompts, RAG, Tuning, Governance

watsonx.ai is the **reasoning plane** of the data fabric. It hosts foundation
models (IBM Granite + curated third-party + your own), exposes them through
the **Prompt Lab** UI / REST `text/generation` API / `cpdctl wx-ai`, and
captures every interaction in **watsonx.governance** factsheets.

## 1. Provision

`pm-20` is the IBM Cloud catalog name for **Watson Machine Learning** — the
service plane underneath every watsonx.ai deployment.

```bash
ibmcloud resource service-instance-create "$WXAI_INSTANCE_NAME" \
  pm-20 v2-standard "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP"

export WX_AI_INSTANCE_ID=$(ibmcloud resource service-instance "$WXAI_INSTANCE_NAME" \
  --output json | jq -r '.[0].guid')
export WX_AI_INSTANCE_CRN=$(ibmcloud resource service-instance "$WXAI_INSTANCE_NAME" \
  --output json | jq -r '.[0].crn')
```

Bind WML to a **deployment space** (created in IKC step):

```bash
curl -X PATCH "https://api.dataplatform.cloud.ibm.com/v2/spaces/$SPACE_ID" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '[{"op":"add","path":"/compute","value":[{
    "name":"wxai-prod","crn":"'"$WX_AI_INSTANCE_CRN"'"
  }]}]'
```

## 2. Deployment methods (pick the right one)

| Method | When | Billed by |
|---|---|---|
| **Provided foundation models** | Standard tasks (chat, summarize, classify) on IBM-curated models like `ibm/granite-3-8b-instruct`, `meta-llama/llama-3-3-70b-instruct`. | Tokens used |
| **Deploy-on-demand** | Need dedicated capacity, no rate limits, but still IBM-curated. | Hour deployed |
| **Custom foundation model** | Bring your own GGUF/HF weights. | Hour deployed |
| **Fine-tuned model** | Started from a provided model + your data in Tuning Studio. | Training CUH + inference tokens |

## 3. Inference a provided model from the CLI

### 3a. Generate a Bearer token (one-liner)

```bash
export IAM_TOKEN=$(curl -s -X POST https://iam.cloud.ibm.com/identity/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=urn:ibm:params:oauth:grant-type:apikey&apikey=$IBM_API_KEY" \
  | jq -r .access_token)
```

### 3b. Single-shot `text/generation`

```bash
curl -X POST "https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/text/generation?version=2024-05-29" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_id":"ibm/granite-3-8b-instruct",
    "project_id":"'"$PROJECT_ID"'",
    "input":"Summarize: <policy text>",
    "parameters":{"decoding_method":"greedy","max_new_tokens":400,"temperature":0.1}
  }'
```

Use `--data-binary @prompt.json` to keep prompts in source control instead
of shell strings — this is the "every Cortex call wrapped in a UDF"
equivalent for watsonx.ai.

### 3c. Chat (`text/chat`, for instruct/chat models)

```bash
curl -X POST "https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/text/chat?version=2024-05-29" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_id":"meta-llama/llama-3-3-70b-instruct",
    "project_id":"'"$PROJECT_ID"'",
    "messages":[
      {"role":"system","content":"You are a careful financial-policy analyst."},
      {"role":"user","content":"What is the cancellation window in policy A1?"}
    ],
    "max_tokens":400
  }'
```

## 4. Prompt template as a deployable asset (prompt-ops)

A *prompt template* lives in a project, gets versioned, and is promoted to a
deployment space — just like any other ML asset. This is the watsonx
equivalent of a Cortex prompt UDF.

```bash
# Create a prompt template asset
cat > /tmp/prompt.json <<'EOF'
{
  "name": "summarize-finance-policy",
  "task_id": "summarization",
  "model_id": "ibm/granite-3-8b-instruct",
  "input": "Summarize the following policy in <= 3 sentences:\n{{policy}}",
  "model_parameters": {"decoding_method": "greedy", "max_new_tokens": 200},
  "model_version": {"number": "1.0.0"}
}
EOF

cpdctl asset create --type-name wx_prompt --project-id "$PROJECT_ID" \
  --file /tmp/prompt.json

# Promote + deploy it
cpdctl wx-ai deployment create \
  --name "summarize-finance-policy-prod" \
  --asset-id "$PROMPT_ASSET_ID" \
  --space-id "$SPACE_ID" \
  --hardware-spec-name S
```

Call the deployed prompt template:

```bash
curl -X POST "https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/deployments/${DEPLOYMENT_ID}/text/generation?version=2024-05-29" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{"parameters":{"prompt_variables":{"policy":"<text>"}}}'
```

## 5. RAG: Milvus on watsonx.data + watsonx.ai

```text
docs → Document AI / Docling → chunk → EMBED → Milvus collection
                                                       │
            user question ─▶ EMBED ─▶ vector search ───┤
                                                       ▼
                                           watsonx.ai text/chat (Granite, Llama, …)
```

### 5a. Provision Milvus inside watsonx.data (one-time)

```bash
cpdctl wx-data service create \
  --service-display-name milvus_rag --service-type milvus --service-size small
```

### 5b. Embed + upsert (Python, runs in a Project notebook or Code Engine job)

```python
from ibm_watsonx_ai import APIClient, Credentials
from ibm_watsonx_ai.foundation_models import Embeddings
from pymilvus import connections, Collection, FieldSchema, CollectionSchema, DataType

creds = Credentials(url=f"https://{IBM_REGION}.ml.cloud.ibm.com", api_key=IBM_API_KEY)
client = APIClient(creds, project_id=PROJECT_ID)

emb = Embeddings(model_id="ibm/slate-125m-english-rtrvr",
                 credentials=creds, project_id=PROJECT_ID)
vectors = emb.embed_documents(["chunk 1", "chunk 2", ...])  # 768-d

connections.connect(uri=MILVUS_URI, token=f"ibmlhapikey_{IBM_ACCOUNT_ID}:{IBM_API_KEY}")
col = Collection("policy_kb")
col.insert([ids, vectors, texts, sources])
col.load()
```

### 5c. Retrieve + generate

```python
from pymilvus import Collection
hits = Collection("policy_kb").search(
    data=[emb.embed_query("what is the cancellation window?")],
    anns_field="vector", param={"metric_type":"COSINE"}, limit=5
)
context = "\n---\n".join(h.entity.get("text") for h in hits[0])

from ibm_watsonx_ai.foundation_models import ModelInference
mdl = ModelInference(model_id="ibm/granite-3-8b-instruct",
                     credentials=creds, project_id=PROJECT_ID)
print(mdl.generate_text(prompt=f"Use context to answer.\n\n{context}\n\nQ: ..."))
```

### 5d. Hybrid search

Milvus 2.5 supports **dense + sparse** hybrid search and BGE-M3 embeddings —
useful when keyword precision matters (policy IDs, ticker symbols).

## 6. Custom foundation model (BYO weights)

```bash
# 1. Upload the model archive to COS
ibmcloud cos object-put --bucket wxai-models --key granite-finetuned.tar.gz \
  --body ./granite-finetuned.tar.gz

# 2. Register as a content asset in the project
cpdctl asset create --type-name wml_model --project-id "$PROJECT_ID" \
  --file ./model-manifest.json

# 3. Deploy on dedicated hardware
cpdctl wx-ai deployment create \
  --name granite-fin-custom-prod \
  --asset-id "$MODEL_ASSET_ID" \
  --space-id "$SPACE_ID" \
  --hardware-spec-name L_GPU_A100  # or H100 in supported regions
```

## 7. Fine-tuning (Tuning Studio / programmatic)

```python
from ibm_watsonx_ai.foundation_models.tune import TuneExperiment

exp = TuneExperiment(creds, project_id=PROJECT_ID)
runner = exp.prompt_tuner(
    name="granite-fin-pt",
    base_model="ibm/granite-3-8b-instruct",
    task_id="classification",
    accumulate_steps=16, batch_size=8, learning_rate=0.3,
    num_epochs=10, verbalizer="{{input}} \n class: {{output}}",
)
run = runner.run(training_data_references=[{
    "type":"connection_asset",
    "connection":{"id": COS_CONN_ID},
    "location":{"bucket":"wxai-tuning","file_name":"train.jsonl"}
}])
print(run.get_run_status())
```

## 8. watsonx.governance / factsheets

Every deployment auto-creates an **AI factsheet**: training data refs,
prompts, evaluation metrics, drift, bias, and the **IKC catalog asset IDs**
the model touched. Wire it on:

```bash
curl -X POST "https://api.aiopenscale.cloud.ibm.com/openscale/v2/data_marts" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{
    "service_instance_crn":"'"$WX_AI_INSTANCE_CRN"'",
    "ikc_instance_id":"'"$IKC_INSTANCE_ID"'"
  }'
```

Monitors you'll want enabled per deployment: `quality`, `fairness`, `drift`,
`generative_ai_quality` (hallucination/toxicity/PII leak), `explainability`.

## 9. AI guardrails (recommended for every prod deployment)

watsonx.ai exposes built-in guardrails via the `moderations` parameter:

```json
"moderations": {
  "hap":   {"input": {"enabled": true, "threshold": 0.5},
            "output": {"enabled": true, "threshold": 0.5}},
  "pii":   {"input": {"enabled": true, "threshold": 0.5},
            "output": {"enabled": true, "threshold": 0.5,
                       "mask": {"remove_entity_value": true}}}
}
```

Use this *in addition to* IKC column masking — IKC stops PII reaching the
prompt; guardrails stop PII leaking back out.

## 10. Common errors

| Symptom | Fix |
|---|---|
| `404 project_id not found` | The space/project lives in a different region. Match `$IBM_REGION`. |
| `403 not entitled to model_id` | The provided model isn't in your plan's region. Check `GET /ml/v1/foundation_model_specs`. |
| `Tokenizer file missing` on custom model | The archive must include `tokenizer.json` + `tokenizer_config.json` at the root. |
| `RateLimit on /text/generation` | Switch to a deploy-on-demand or a custom-deployed model. |

## 11. Where next

- One-script end-to-end RAG over governed Iceberg → `../recipes.md`
- Pair with watsonx.data Milvus for vectors → `../watsonx-data/watsonx-data.md`
- Track lineage from data → model → prompt → `../knowledge-catalog/knowledge-catalog.md`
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
# IBM Cloud + Cloud Pak for Data — Authentication & CLI Setup

Goal: from a fresh shell to a fully working `ibmcloud` + `cpdctl` setup that
can drive **watsonx.data**, **watsonx.ai**, **IKC**, **DataStage**, and **COS**.

## 0. Required environment

```bash
export IBM_API_KEY=...                 # user or service-ID API key
export IBM_REGION=us-south             # us-south | us-east | eu-de | eu-gb | au-syd | ca-tor | jp-tok
export IBM_RESOURCE_GROUP=Default      # or rg-datafabric
```

## 1. Login (the exact command requested)

```bash
ibmcloud login --apikey "$IBM_API_KEY" -r us-south
ibmcloud target -g "$IBM_RESOURCE_GROUP"
ibmcloud target                               # confirm account + region + rg
```

For SSO / federated users without an API key:

```bash
ibmcloud login --sso -r us-south              # opens browser, returns one-time code
```

For an enterprise with multiple accounts:

```bash
ibmcloud account list
ibmcloud target -c <ACCOUNT_ID>
```

## 2. Plugins required by the fabric

```bash
ibmcloud plugin install -f cloud-object-storage     # COS buckets backing the lakehouse
ibmcloud plugin install -f cloud-pak-for-data       # CP4D / watsonx provisioning helpers
ibmcloud plugin install -f code-engine              # serverless runtime for agents / APIs
ibmcloud plugin install -f kubernetes-service       # IKS/ROKS clusters (optional)
ibmcloud plugin install -f schematics               # Terraform workspaces (IaC)
ibmcloud plugin install -f catalogs-management      # private catalogs (optional)
ibmcloud plugin install -f observe-service          # IBM Cloud Logs / Monitoring (optional)

ibmcloud plugin list                                # verify
ibmcloud plugin update --all -f                     # keep current
```

## 3. Install `cpdctl` (the actual data-fabric CLI)

`ibmcloud` provisions services; `cpdctl` operates *inside* them (projects,
assets, watsonx.data engines, watsonx.ai deployments, DataStage flows).

```bash
platform=$(uname -s | tr '[A-Z]' '[a-z]')
arch=$(uname -m | sed 's/x86_64/amd64/')
curl -fsSLO "https://github.com/IBM/cpdctl/releases/latest/download/cpdctl_${platform}_${arch}.tar.gz"
tar -xzf "cpdctl_${platform}_${arch}.tar.gz"
sudo mv cpdctl /usr/local/bin/ && cpdctl version
```

Verify the top-level commands you'll actually use:

```text
cpdctl wx-data ...    # watsonx.data
cpdctl wx-ai ...      # watsonx.ai
cpdctl asset ...      # IKC / project / catalog assets
cpdctl project ...    # analytics projects
cpdctl space ...      # deployment spaces
cpdctl connection ... # data source connections (used by IKC + DataStage)
cpdctl datastage ...  # DataStage flows
cpdctl ml ...         # Watson Machine Learning (legacy ML deployments)
cpdctl job ...        # scheduled jobs
cpdctl pipeline ...   # Orchestration Pipelines
```

## 4. Link `cpdctl` to your `ibmcloud` session (no second login)

This is the cleanest path for **watsonx as a Service on IBM Cloud**:

```bash
cpdctl config profile set wx --ibmcloud
cpdctl config profile use wx
cpdctl config profile list
```

For **Cloud Pak for Data Software (on-prem / ROKS)** use a manual profile:

```bash
cpdctl config profile set cpd \
  --url   "https://cpd-cpd.apps.<cluster>.<domain>" \
  --username "$CPD_USERNAME" \
  --apikey   "$CPD_APIKEY"
cpdctl config profile use cpd
```

For **GovCloud (FedRAMP)**:

```bash
cpdctl config profile set govcloud \
  --url https://dai.ibmforusgov.com --apikey "$GOVCLOUD_APIKEY"
```

## 5. Get the IDs every later command needs

```bash
# IBM Cloud account
export IBM_ACCOUNT_ID=$(ibmcloud account show --output json | jq -r .account_id)

# Resource group GUID
export IBM_RG_ID=$(ibmcloud resource group "$IBM_RESOURCE_GROUP" --output json \
  | jq -r '.[0].id')

# COS instance + CRN (used by watsonx.data bucket registration)
export COS_INSTANCE_CRN=$(ibmcloud resource service-instance "$COS_INSTANCE_NAME" \
  --output json | jq -r '.[0].crn')

# watsonx.data instance GUID (REQUIRED for every cpdctl wx-data call)
export WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance "$WXD_INSTANCE_NAME" \
  --output json | jq -r '.[0].guid')
cpdctl config profile set wx --wx-data-instance-id "$WX_DATA_INSTANCE_ID"

# watsonx.ai (Watson Machine Learning) instance GUID
export WX_AI_INSTANCE_ID=$(ibmcloud resource service-instance "$WXAI_INSTANCE_NAME" \
  --output json | jq -r '.[0].guid')

# Default deployment space (create one if missing — see watsonx-ai/watsonx-ai.md)
export WX_SPACE_ID=$(cpdctl space list --output json \
  -j 'resources[0].metadata.id' --raw-output)
```

## 6. Service IDs, API keys, access groups (production)

Never automate with a personal user key. Bind everything to a **service ID**
inside an **access group**.

```bash
# Service ID for automation
ibmcloud iam service-id-create "sid-datafabric-ci" \
  --description "CI/CD for the data fabric"
export SID_CRN=$(ibmcloud iam service-id sid-datafabric-ci --output json | jq -r '.crn')

# API key for the service ID (store in your secret manager)
ibmcloud iam service-api-key-create "key-ci" sid-datafabric-ci \
  --description "CI key" --file ~/sid-ci.json

# Access group + policies
ibmcloud iam access-group-create ag-datafabric-admin
ibmcloud iam access-group-service-id-add ag-datafabric-admin sid-datafabric-ci

# Grant rights on the services that make up the fabric
for svc in cloud-object-storage lakehouse pm-20 \
           data-science-experience watsonx-governance dataconnect-cloud; do
  ibmcloud iam access-group-policy-create ag-datafabric-admin \
    --roles Editor,Manager --service-name "$svc"
done
```

Tip: `pm-20` is the IBM Cloud catalog name for Watson Machine Learning
(the engine behind watsonx.ai deployments). `lakehouse` is watsonx.data.

## 7. Trusted profiles (workload identity, no static keys)

Use this when the CLI runs inside Code Engine or an IKS pod and you don't
want to embed an API key.

```bash
ibmcloud iam trusted-profile-create tp-codeengine \
  --description "Workload identity for Code Engine"
# Bind the trusted profile to a compute identity (Code Engine project, IKS service-account, …)
# Then in the workload:
ibmcloud login --trusted-profile tp-codeengine --no-region
```

## 8. Secrets: where to keep `IBM_API_KEY`

- Local dev: 1Password / macOS keychain, sourced via `op read` or `security`.
- CI: GitHub Actions / GitLab CI **masked secret** named `IBM_API_KEY`.
- Runtime workloads: **IBM Cloud Secrets Manager** + trusted profile, or
  HashiCorp Vault. `cpdctl` supports Vault for secret resolution (see
  watsonx.data release notes — added in CPDCTL 1.8.x).

## 9. Troubleshooting

| Symptom | Fix |
|---|---|
| `BXNIM0408E ... API key could not be found` | Re-export `IBM_API_KEY`, confirm it's a *user* or *service-ID* key, not an HMAC pair. |
| `cpdctl` works locally but fails in CI with `401` | The CI shell never ran `ibmcloud login`. Add `ibmcloud login --apikey "$IBM_API_KEY" -r "$IBM_REGION"` before `cpdctl config profile set --ibmcloud`. |
| `cpdctl wx-data ... 404 instance not found` | `WX_DATA_INSTANCE_ID` not set, or set to a different region's instance. The instance GUID is region-scoped. |
| `Bucket registration test connection failed` | Use the **direct** endpoint, not the public one, if the COS bucket has "Public access: No". |
| `403 forbidden` calling watsonx.ai | The service ID needs the `DATABASE ROLE` equivalent — assign `Editor`+`Manager` on `pm-20` *and* `Reader` on the project/space. |
| `cpdctl asset ... requires --project-id` | All asset commands are scoped to a project, space, or catalog. Pass `--project-id`, `--space-id`, or `--catalog-id`. |

## 10. What's next

Once `cpdctl wx-data engine list` and `cpdctl project list` both succeed,
proceed to:

- [`watsonx-data/watsonx-data.md`](../watsonx-data/watsonx-data.md) — provision the lakehouse.
- [`knowledge-catalog/knowledge-catalog.md`](../knowledge-catalog/knowledge-catalog.md) — set up governance.
- [`watsonx-ai/watsonx-ai.md`](../watsonx-ai/watsonx-ai.md) — deploy foundation models.
- [`recipes.md`](../recipes.md) — end-to-end one-script greenfield.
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
