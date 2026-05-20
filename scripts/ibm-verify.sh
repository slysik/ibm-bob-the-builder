#!/usr/bin/env bash
# scripts/ibm-verify.sh
#
# Validates that the rotated IBM Cloud API key in .env.ibm can drive runtime
# operations across the watsonx data fabric. Each step prints PASS / FAIL.
#
#   ./scripts/ibm-verify.sh

set -u
PASS="\033[32m✓\033[0m"; FAIL="\033[31m✗\033[0m"; WARN="\033[33m!\033[0m"
fail=0
step() { printf "\n── %s\n" "$*"; }
ok()   { printf "  $PASS %s\n" "$*"; }
ng()   { printf "  $FAIL %s\n" "$*"; fail=$((fail+1)); }
warn() { printf "  $WARN %s\n" "$*"; }

# 0. Tools on PATH
step "0. Tools available"
for t in ibmcloud cpdctl jq curl; do
  if command -v "$t" >/dev/null 2>&1; then ok "$t found at $(command -v $t)"; else ng "$t NOT on PATH"; fi
done
[[ $fail -gt 0 ]] && { echo "Install missing tools first."; exit 1; }

# 1. Load key
step "1. Load key from .env.ibm"
if ! source ./scripts/ibm-env.sh 2>&1; then
  ng "ibm-env.sh failed — fix .env.ibm before retrying"
  exit 1
fi
ok "IBM_API_KEY loaded (len=${#IBM_API_KEY}, region=$IBM_REGION)"

# 2. IAM token exchange (the most direct test of the key)
step "2. IAM token exchange (cloud.ibm.com)"
RESP=$(curl -s -X POST https://iam.cloud.ibm.com/identity/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=urn:ibm:params:oauth:grant-type:apikey&apikey=$IBM_API_KEY")
if echo "$RESP" | jq -e .access_token >/dev/null 2>&1; then
  ok "IAM token issued ($(echo "$RESP" | jq -r '.expires_in')s lifetime)"
  IAM_TOKEN=$(echo "$RESP" | jq -r .access_token)
else
  ng "IAM rejected the key: $(echo "$RESP" | jq -r '.errorCode + \" — \" + .errorMessage')"
  echo "    See https://cloud.ibm.com/docs/account?topic=account-iam-troubleshoot for $(echo "$RESP" | jq -r .errorCode)"
  exit 1
fi

# 2b. Account freeze check (decode JWT 'account.frozen' claim)
PAYLOAD=$(echo "$IAM_TOKEN" | cut -d. -f2)
case $((${#PAYLOAD} % 4)) in 2) PAYLOAD="${PAYLOAD}==" ;; 3) PAYLOAD="${PAYLOAD}=" ;; esac
ACCT_JSON=$(echo "$PAYLOAD" | tr '_-' '/+' | base64 -d 2>/dev/null | jq -c '.account // {}')
if echo "$ACCT_JSON" | jq -e '.frozen == true' >/dev/null 2>&1; then
  ng "ACCOUNT IS FROZEN (jwt.account.frozen=true). Billable ops will silently fail."
  echo "    Reads (catalog list, provisioning Lite) work; foundation-model inference"
  echo "    and engine compute calls will 500 or hang."
  echo "    Fix: https://cloud.ibm.com/billing/payment → Add credit card (upgrade to PAYG)."
  echo "    The freeze clears within minutes after card-on-file succeeds."
else
  ok "Account NOT frozen (billable ops should work)."
fi

# 3. ibmcloud login
step "3. ibmcloud login --apikey ... -r $IBM_REGION"
if ibmcloud login --apikey "$IBM_API_KEY" -r "$IBM_REGION" -g "$IBM_RESOURCE_GROUP" --quiet >/tmp/iclogin 2>&1; then
  ok "logged in as $(ibmcloud target --output json | jq -r '.user.user_email')"
  ok "account: $(ibmcloud target --output json | jq -r '.account.name + \" (\" + .account.guid + \")\"')"
  ok "region:  $(ibmcloud target --output json | jq -r .region.name)"
  ok "rg:      $(ibmcloud target --output json | jq -r .resource_group.name)"
else
  ng "ibmcloud login failed:"
  sed 's/^/      /' /tmp/iclogin
  exit 1
fi

# 4. Account ID, account-scoped sanity calls
step "4. Account-scoped reads"
export IBM_ACCOUNT_ID=$(ibmcloud account show --output json | jq -r .account_id)
ok "account_id=$IBM_ACCOUNT_ID"

# Resource groups (every key should at least see Default)
if ibmcloud resource groups --output json 2>/dev/null | jq -e 'length>0' >/dev/null; then
  ok "$(ibmcloud resource groups --output json | jq 'length') resource group(s) visible"
else
  ng "no resource groups visible — key may lack Viewer role on the account"
fi

# 5. watsonx-related services (any of these may legitimately be 0)
step "5. watsonx data-fabric services in $IBM_REGION"
for svc in cloud-object-storage lakehouse pm-20 data-stage data-virtualization data-science-experience; do
  n=$(ibmcloud resource service-instances --service-name "$svc" --output json 2>/dev/null | jq 'length // 0')
  if [[ "$n" -gt 0 ]]; then ok "$svc: $n instance(s)"; else warn "$svc: 0 instances (provision with recipes.md R1 if needed)"; fi
done

# 6. cpdctl link
step "6. cpdctl ↔ ibmcloud session"
if cpdctl config profile set wx --ibmcloud >/dev/null 2>&1; then
  cpdctl config profile use wx >/dev/null
  ok "cpdctl profile 'wx' linked to ibmcloud session"
else
  ng "cpdctl config profile set --ibmcloud failed"
fi

# 7. cpdctl asset listing as a runtime smoke test
step "7. cpdctl runtime smoke test"
if cpdctl project list --output json >/tmp/projlist 2>&1; then
  n=$(jq '.resources|length' /tmp/projlist)
  ok "cpdctl project list returned $n project(s)"
else
  warn "cpdctl project list failed — likely no IKC / Watson Studio instance yet:"
  sed 's/^/      /' /tmp/projlist
fi

# 8. ML region endpoint reachable (proves watsonx.ai data plane works)
step "8. watsonx.ai endpoint ($IBM_REGION)"
WXAI_URL="https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/foundation_model_specs?version=2024-05-29&limit=1"
code=$(curl -s -o /tmp/wxai -w "%{http_code}" -H "Authorization: Bearer $IAM_TOKEN" "$WXAI_URL")
case "$code" in
  200) ok "watsonx.ai reachable, foundation_model_specs OK" ;;
  401|403) ng "watsonx.ai $code — service ID lacks Editor/Viewer on pm-20" ;;
  404) warn "no watsonx.ai (pm-20) instance in this region yet (HTTP 404)" ;;
  *)   warn "watsonx.ai unexpected HTTP $code: $(head -c200 /tmp/wxai)" ;;
esac

# Summary
echo ""
if [[ $fail -eq 0 ]]; then
  printf "$PASS  All hard checks passed. Warnings above are expected for an empty account.\n"
  exit 0
else
  printf "$FAIL  %d check(s) failed. Fix above before continuing.\n" "$fail"
  exit 1
fi
