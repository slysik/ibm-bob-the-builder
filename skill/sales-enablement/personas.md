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
