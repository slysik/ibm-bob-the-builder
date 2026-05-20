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
