# scripts/ — IBM Data Fabric Toolkit

Every script here was built during the watsonx data fabric work and
is meant to be reused. Don't reinvent these in a future session.

## Quick reference

| Script | Purpose | One-liner |
|---|---|---|
| `ibm-env.sh` | Load `IBM_API_KEY` from `.env.ibm`; sanity-checks the key | `source ./scripts/ibm-env.sh` |
| `ibm-env.sh login` | Same, plus `ibmcloud login -r us-south -g Default` | `source ./scripts/ibm-env.sh login` |
| `ibm-verify.sh` | 8-step end-to-end CLI smoke test; checks **frozen account** flag | `./scripts/ibm-verify.sh` |
| `presto-query.sh` | Curl-only Presto wire-protocol client (works on Enterprise; blocked on Lite by AMS) | `./scripts/presto-query.sh <host> "SELECT 1"` |
| `build-mobile-docs.sh` | Bundle skill MDs into iPhone-friendly HTML + EPUB + combined MD | `./scripts/build-mobile-docs.sh` |
| `mobile-head.html` | Mobile CSS + JS injected into HTML output (don't run directly) | — |
| `spark/payments_e2e.py` | PySpark CREATE/INSERT/SELECT on `iceberg_finance` (submit via `cpdctl wx-data sparkjob create`) | See `SESSION-STATE.md` |

## Required tools — installation

These aren't installed by default on macOS. Install once per machine:

```bash
# IBM Cloud CLI (note: pin a version; the `/latest/` URL 404s for binaries)
cd /tmp && curl -fsSL \
  "https://download.clis.cloud.ibm.com/ibm-cloud-cli-dn/2.43.0/binaries/IBM_Cloud_CLI_2.43.0_macos_arm64.tgz" \
  -o ibmcloud.tgz
tar -xzf ibmcloud.tgz
mkdir -p ~/.local/bin
cp IBM_Cloud_CLI/ibmcloud ~/.local/bin/
chmod +x ~/.local/bin/ibmcloud

# cpdctl — extract to a clean dir, /tmp/cpdctl-extract trick avoids tar perm warnings
mkdir -p /tmp/cpdctl-extract
platform=$(uname -s | tr '[A-Z]' '[a-z]')
arch=$(uname -m)  # arm64 on Apple Silicon
curl -fsSL "https://github.com/IBM/cpdctl/releases/latest/download/cpdctl_${platform}_${arch}.tar.gz" \
  -o /tmp/cpdctl.tgz
tar -xzf /tmp/cpdctl.tgz -C /tmp/cpdctl-extract
cp /tmp/cpdctl-extract/cpdctl ~/.local/bin/
chmod +x ~/.local/bin/cpdctl

# IBM Cloud plugins
export PATH="$HOME/.local/bin:$PATH"
ibmcloud plugin install -f cloud-object-storage
ibmcloud plugin install -f cloud-pak-for-data
ibmcloud plugin install -f code-engine

# Always export PATH before invoking ibmcloud / cpdctl:
export PATH="$HOME/.local/bin:$PATH"
```

## Daily workflow

```bash
# 1. Load credentials + log in
source ./scripts/ibm-env.sh login

# 2. Verify everything works (and check for the frozen-account flag)
./scripts/ibm-verify.sh

# 3. Do work (e.g., query watsonx.data, submit Spark jobs, refresh docs)
# Example:
WXD_CRN=$(ibmcloud resource service-instance wxd-dev --output json | jq -r '.[0].crn')
cpdctl wx-data bucket list --instance-id "$WXD_CRN"
```

## Script details

### `ibm-env.sh`

Reads `.env.ibm` (an IBM Cloud API-key JSON file in the format
`ibmcloud iam api-key-create --file` produces) and exports
`IBM_API_KEY` plus default region/RG.

**Critical sanity checks** (prevents common mistakes):

1. Rejects empty or placeholder values.
2. Rejects values that look like the IBM-generated **key name** instead
   of the secret — e.g., `cpd-apikey-IBMid-EXAMPLE-2026-05-19T13:20:16Z`
   is a name, not a key. (We hit this in session.)
3. Rejects values containing whitespace (common paste artifact).

Pass `login` as first arg to also run `ibmcloud login`.

### `ibm-verify.sh`

Eight-step end-to-end test. Use this whenever something feels wrong.

| Step | Checks |
|---|---|
| 0 | Tools on PATH: `ibmcloud`, `cpdctl`, `jq`, `curl` |
| 1 | `.env.ibm` loads + key passes sanity checks |
| 2 | IAM token exchange succeeds (the most direct test of the key) |
| **2b** | **JWT `account.frozen` flag** — billable ops will fail if `true` |
| 3 | `ibmcloud login --apikey ... -r us-south` succeeds |
| 4 | Account-scoped reads work (resource groups list) |
| 5 | watsonx data-fabric services are reachable (warning, not error, if empty) |
| 6 | `cpdctl config profile set --ibmcloud` link works |
| 7 | `cpdctl project list` returns (runtime smoke test) |
| 8 | watsonx.ai endpoint reachable (`GET /ml/v1/foundation_model_specs`) |

Exit code is non-zero if any hard check fails. **Run this first when
debugging any issue.**

### `presto-query.sh`

Tiny curl-only Presto client. Currently blocked on Lite plan by AMS
auth (no external endpoint). Will work once on Enterprise — keep for
future reference.

```bash
./scripts/presto-query.sh <engine_host> "SELECT 1 AS hello"
```

Auth: HTTPS Basic with `ibmlhapikey_${IBM_ACCOUNT_ID}` / `${IBM_API_KEY}`.

### `build-mobile-docs.sh`

Concatenates all 21 MDs in `~/.agents/skills/watsonx-data-fabric/`
into a logical reading order (sales SME first, technical reference
second) and emits:

- `mobile/watsonx-data-fabric.html` — single-file, mobile-optimized
  (dark mode, clickable TOC, big touch targets, offline-friendly).
- `mobile/watsonx-data-fabric.epub` — Apple Books format.
- `mobile/watsonx-data-fabric.md` — combined source, for other MD
  viewers.
- Also copies all three to `~/iCloud Drive/watsonx-fabric/` so they
  appear on the iPhone Files app within seconds.

Run after any skill edit.

### `mobile-head.html`

Don't run this directly — it's a fragment pandoc injects into the HTML
`<head>` via `-H scripts/mobile-head.html`. Contains:

- Viewport + safe-area-insets for iPhone notch
- Light/dark mode CSS variables
- Mobile-friendly type ramp + touch targets
- Horizontally-scrollable tables and code blocks
- Floating "back to top" button

### `spark/payments_e2e.py`

PySpark application that does the **A1 + A2 demo** end-to-end:

1. `CREATE SCHEMA iceberg_finance.raw`
2. `CREATE TABLE iceberg_finance.raw.payments` (Iceberg v2, day-partitioned)
3. INSERT 100 synthetic rows
4. SELECT + aggregate
5. Iceberg housekeeping (snapshots, partitions)

Submit via:

```bash
cpdctl wx-data sparkjob create \
  --instance-id "$WX_DATA_INSTANCE_CRN" \
  --engine-id spark0 \
  --local-path  scripts/spark/payments_e2e.py \
  --bucket-name wxd-dev-finance-a0f7d9ce \
  --api-key     "$IBM_API_KEY"
```

**Currently blocked** by the Lite Spark `bucket_missing` issue + frozen
account. Will work after PAYG upgrade + Spark engine recreation. See
`SESSION-STATE.md` "What's blocked".

## When you add a new script

Add it to the table at top of this file. Use the same conventions:

- `#!/usr/bin/env bash` with `set -euo pipefail`
- Tools on PATH expected: `ibmcloud`, `cpdctl`, `jq`
- Pull credentials via `source ./scripts/ibm-env.sh`
- Never print secrets to stdout
- Exit non-zero on real failures

## Why scripts/ and not Pi extensions

These are intentionally **shell + Python**, not Pi `.ts` extensions,
for three reasons:

1. **Portability** — they run in any shell, including CI, without Pi.
2. **Auditability** — `bash -x` is universally readable.
3. **No Pi runtime dependency** — useful when you just need to verify
   an IBM Cloud state quickly.

If you want a Pi-native extension that wraps these (e.g., a slash
command `/ibm-verify`), build it in `extensions/` and have it shell out.
