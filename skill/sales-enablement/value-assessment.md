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
