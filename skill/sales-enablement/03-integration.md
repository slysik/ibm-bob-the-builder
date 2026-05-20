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
