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
