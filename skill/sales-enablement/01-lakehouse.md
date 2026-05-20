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
