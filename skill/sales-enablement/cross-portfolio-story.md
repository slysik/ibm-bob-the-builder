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
