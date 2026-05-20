# ibm-bob-the-builder — Agent Context

If you're a fresh AI agent (Claude, Pi, anything reading project context)
loaded into this repo: this file is your bootstrap.

## What this repo is

A complete, opinionated skill for building anything on the **IBM watsonx
data fabric** — lakehouse, governance, integration, AI, and streaming.

**Two layered uses**:

1. **As a skill source.** Copy `skill/` to `~/.agents/skills/watsonx-data-fabric/`
   on any machine and it auto-loads in any Pi or Claude Code session via
   `find-skills` whenever the conversation touches IBM / watsonx /
   lakehouse / Snowflake / Databricks / etc.
2. **As a portable IBM Cloud toolkit.** `scripts/` has the CLI helpers
   (key loader, verifier, Presto client, mobile-docs builder, PySpark
   job) — clone, install IBMs `ibmcloud` + `cpdctl`, source `ibm-env.sh`,
   and you're building in IBM Cloud within 10 minutes.

## Start here

Always read in this order:

1. [`README.md`](README.md) — the front page, what's where.
2. [`SESSION-STATE.md`](SESSION-STATE.md) — current state of provisioned
   IBM resources + open work (if any) for this clone.
3. [`skill/SKILL.md`](skill/SKILL.md) — the 21-doc index + mental model.
4. [`skill/lessons-learned.md`](skill/lessons-learned.md) — **before
   debugging anything weird** in IBM CLI.

## Operating principles

These are the patterns that worked when this skill was built. **Adopt
them; don't reinvent them.**

1. **Discover before guessing.** `cpdctl <cmd> --help`,
   `ibmcloud catalog service <name>`, decode the JWT, fetch the OpenAPI.
   Solved more bugs than any speculative fix.
2. **Lessons-learned is a live file.** Every non-obvious finding gets a
   dated entry in `skill/lessons-learned.md` *immediately*. Future
   sessions never re-discover.
3. **Patch the skill as you learn.** When IBM rebrands, when an API
   changes, when a `cpdctl` flag is renamed — patch the relevant
   sub-doc in the same turn.
4. **Verify-before-trust for secrets.** The IBM Cloud frozen-account
   flag (`jwt.account.frozen`) is the canonical example: billable ops
   fail silently, reads succeed. Build that check into your tooling
   (it's already in `scripts/ibm-verify.sh`).
5. **Save snapshots of external sources.** When an authoritative spec
   (OpenAPI, product page, release notes) is consequential, save a
   copy + a `SNAPSHOT_DATE`. Diff later to spot breaking changes.
   `skill/v3-api/watsonxdata-v3.openapi.json` is the template pattern.
6. **Sales + technical in one skill.** Technical credibility makes
   sales pitches land in an enterprise SME interview. Don't separate.
7. **Don't fight Lite-plan limitations.** External Presto auth, Spark
   recreate, billable AI inference all fail on Lite trial. Document
   the limitation; pivot the demo. Burning hours debugging Lite
   quirks is unproductive.

## Tooling expectations

- **`ibmcloud`** CLI (~v2.43+) — install per `scripts/README.md`
- **`cpdctl`** (~1.8.217+) — install per `scripts/README.md`
- **`jq`, `curl`** — standard
- **`pandoc`** (only if rebuilding `mobile/` docs)
- **`bun`, `node`** — optional, only if extending with Pi extensions

Always `export PATH="$HOME/.local/bin:$PATH"` before invoking IBM CLIs
— they're not in the default PATH after the install script.

## Secrets hygiene

- `.env.ibm` (and any `.env.*` not ending in `.sample`) is gitignored.
- The `ibm-env.sh` loader refuses to export values that look like IBM
  key *names* (e.g., `cpd-apikey-IBMid-...-Z`) — those are labels, not
  secrets. IBM only shows the real secret once at creation time.
- HMAC keys must be written to `chmod 600` files; never echo to stdout.

## If you're a sales SME (the role this skill was built for)

The fastest path to interview-ready:

1. [`skill/sales-enablement/README.md`](skill/sales-enablement/README.md)
   for the 30/60/90 plan.
2. [`skill/sales-enablement/01-lakehouse.md`](skill/sales-enablement/01-lakehouse.md)
   through [`04-streaming.md`](skill/sales-enablement/04-streaming.md)
   to memorize the 60-second pitches.
3. [`skill/sales-enablement/cross-portfolio-story.md`](skill/sales-enablement/cross-portfolio-story.md)
   for the integrated narrative.
4. [`skill/sales-enablement/interview-prep.md`](skill/sales-enablement/interview-prep.md)
   to drill STAR templates.

The mobile-friendly version in [`mobile/`](mobile/) is recommended for
reading on an iPhone — open `watsonx-data-fabric.html` in Safari and add
to your home screen.

## If you're a builder (engineer / SE)

Start with hands-on:

1. Provision via [`skill/recipes.md`](skill/recipes.md) R1 (greenfield).
2. Run an ingestion via R2 (CSV → Iceberg).
3. Layer RAG via R3 (Milvus + Granite).
4. Read [`skill/v3-api/v3-api.md`](skill/v3-api/v3-api.md) for direct REST
   when `cpdctl` is too limited.

## License & origin

MIT. Built by [@slysik](https://github.com/slysik). Not affiliated with
IBM. The information here reflects publicly-available IBM documentation
and field-tested experience as of mid-2026 — verify current product
naming + pricing before any commercial commitment.
