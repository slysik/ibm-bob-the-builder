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
