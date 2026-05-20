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
