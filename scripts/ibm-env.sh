#!/usr/bin/env bash
# Source this file to load IBM Cloud credentials into the current shell.
#   source ./scripts/ibm-env.sh
#
# Reads .env.ibm (the JSON file produced by `ibmcloud iam api-key-create --file`)
# and exports IBM_API_KEY plus the defaults the watsonx-data-fabric skill expects.

set -eu

ENV_FILE="${IBM_ENV_FILE:-$(dirname "${BASH_SOURCE[0]:-$0}")/../.env.ibm}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "✗ $ENV_FILE not found. Copy .env.ibm.sample to .env.ibm and add your key." >&2
  return 1 2>/dev/null || exit 1
fi

if ! command -v jq >/dev/null 2>&1; then
  echo "✗ jq is required (brew install jq)" >&2
  return 1 2>/dev/null || exit 1
fi

export IBM_API_KEY="$(jq -r .apikey "$ENV_FILE")"
export IBM_REGION="${IBM_REGION:-us-south}"
export IBM_RESOURCE_GROUP="${IBM_RESOURCE_GROUP:-Default}"

# --- Sanity checks --------------------------------------------------------
# A real IBM Cloud platform API key is ~44 random URL-safe chars with no prefix.
# Common mistakes we catch up-front instead of failing at login time:
#   1. apikey field missing / placeholder.
#   2. User pasted the key NAME (e.g. "cpd-apikey-IBMid-...-2026-...Z") into the
#      apikey field. The name has a timestamp suffix and is much longer.
#   3. apikey contains whitespace (common paste artifact).
if [[ -z "$IBM_API_KEY" || "$IBM_API_KEY" == "null" || "$IBM_API_KEY" == REPLACE_WITH_* ]]; then
  echo "✗ apikey field in $ENV_FILE is empty or still the placeholder." >&2
  unset IBM_API_KEY; return 1 2>/dev/null || exit 1
fi
if [[ "$IBM_API_KEY" == cpd-apikey-* || "$IBM_API_KEY" == IBMid-* ]]; then
  cat >&2 <<EOF
✗ The value in $ENV_FILE looks like the API key *name* IBM Cloud auto-generates,
  not the secret itself. You probably saved the JSON before clicking "Show" /
  "Copy" in the console.

  Fix:
    ibmcloud login --sso -r us-south
    ibmcloud iam api-key-create datafabric-runtime \\
      -d "Runtime ops for watsonx data fabric" --file ./.env.ibm
    chmod 600 ./.env.ibm
EOF
  unset IBM_API_KEY; return 1 2>/dev/null || exit 1
fi
if [[ "$IBM_API_KEY" =~ [[:space:]] ]]; then
  echo "✗ apikey in $ENV_FILE contains whitespace. Re-copy the value." >&2
  unset IBM_API_KEY; return 1 2>/dev/null || exit 1
fi

echo "✓ IBM_API_KEY loaded from $ENV_FILE (region=$IBM_REGION, rg=$IBM_RESOURCE_GROUP)"

# Optional: log in immediately if the user passed `login` as the first arg
if [[ "${1:-}" == "login" ]]; then
  if ! command -v ibmcloud >/dev/null 2>&1; then
    echo "✗ ibmcloud CLI not installed. See https://cloud.ibm.com/docs/cli" >&2
    return 1 2>/dev/null || exit 1
  fi
  ibmcloud login --apikey "$IBM_API_KEY" -r "$IBM_REGION"
  ibmcloud target -g "$IBM_RESOURCE_GROUP"
fi
