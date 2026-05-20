#!/usr/bin/env bash
# Tiny CLI client for watsonx.data Presto.
#   ./scripts/presto-query.sh <engine_host> "<sql>"
# Auth: HTTPS Basic with ibmlhapikey_<IBM_ACCOUNT_ID> / $IBM_API_KEY
# Requires IBM_ACCOUNT_ID + IBM_API_KEY in env.

set -eu
HOST="${1:?engine host required}"
SQL="${2:?SQL required}"
: "${IBM_API_KEY:?must export IBM_API_KEY}"
: "${IBM_ACCOUNT_ID:?must export IBM_ACCOUNT_ID}"

USER="ibmlhapikey_${IBM_ACCOUNT_ID}"
AUTH=$(printf '%s:%s' "$USER" "$IBM_API_KEY" | base64)

# 1. Submit
resp=$(curl -sS -X POST "https://${HOST}:443/v1/statement" \
  -H "Authorization: Basic $AUTH" \
  -H "X-Presto-User: $USER" \
  -H "Content-Type: text/plain" \
  --data "$SQL")

# 2. Poll nextUri until done
echo "$resp" > /tmp/presto.last
out=""
while true; do
  state=$(echo "$resp" | jq -r '.stats.state // "UNKNOWN"')
  next=$(echo "$resp"  | jq -r '.nextUri // empty')
  err=$(echo "$resp"   | jq -r '.error.message // empty')
  data=$(echo "$resp"  | jq -c '.data // empty')
  cols=$(echo "$resp"  | jq -c '.columns // empty')
  [[ -n "$cols" && -z "$out" ]] && out="$cols"
  [[ -n "$data"  ]] && echo "$data"
  [[ -n "$err"   ]] && { echo "ERROR: $err" >&2; exit 1; }
  [[ -z "$next"  ]] && break
  sleep 0.4
  resp=$(curl -sS "$next" -H "Authorization: Basic $AUTH" -H "X-Presto-User: $USER")
done
echo "# state=$state cols=$out" >&2
