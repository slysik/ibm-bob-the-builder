# IBM Cloud + Cloud Pak for Data — Authentication & CLI Setup

Goal: from a fresh shell to a fully working `ibmcloud` + `cpdctl` setup that
can drive **watsonx.data**, **watsonx.ai**, **IKC**, **DataStage**, and **COS**.

## 0. Required environment

```bash
export IBM_API_KEY=...                 # user or service-ID API key
export IBM_REGION=us-south             # us-south | us-east | eu-de | eu-gb | au-syd | ca-tor | jp-tok
export IBM_RESOURCE_GROUP=Default      # or rg-datafabric
```

## 1. Login (the exact command requested)

```bash
ibmcloud login --apikey "$IBM_API_KEY" -r us-south
ibmcloud target -g "$IBM_RESOURCE_GROUP"
ibmcloud target                               # confirm account + region + rg
```

For SSO / federated users without an API key:

```bash
ibmcloud login --sso -r us-south              # opens browser, returns one-time code
```

For an enterprise with multiple accounts:

```bash
ibmcloud account list
ibmcloud target -c <ACCOUNT_ID>
```

## 2. Plugins required by the fabric

```bash
ibmcloud plugin install -f cloud-object-storage     # COS buckets backing the lakehouse
ibmcloud plugin install -f cloud-pak-for-data       # CP4D / watsonx provisioning helpers
ibmcloud plugin install -f code-engine              # serverless runtime for agents / APIs
ibmcloud plugin install -f kubernetes-service       # IKS/ROKS clusters (optional)
ibmcloud plugin install -f schematics               # Terraform workspaces (IaC)
ibmcloud plugin install -f catalogs-management      # private catalogs (optional)
ibmcloud plugin install -f observe-service          # IBM Cloud Logs / Monitoring (optional)

ibmcloud plugin list                                # verify
ibmcloud plugin update --all -f                     # keep current
```

## 3. Install `cpdctl` (the actual data-fabric CLI)

`ibmcloud` provisions services; `cpdctl` operates *inside* them (projects,
assets, watsonx.data engines, watsonx.ai deployments, DataStage flows).

```bash
platform=$(uname -s | tr '[A-Z]' '[a-z]')
arch=$(uname -m | sed 's/x86_64/amd64/')
curl -fsSLO "https://github.com/IBM/cpdctl/releases/latest/download/cpdctl_${platform}_${arch}.tar.gz"
tar -xzf "cpdctl_${platform}_${arch}.tar.gz"
sudo mv cpdctl /usr/local/bin/ && cpdctl version
```

Verify the top-level commands you'll actually use:

```text
cpdctl wx-data ...    # watsonx.data
cpdctl wx-ai ...      # watsonx.ai
cpdctl asset ...      # IKC / project / catalog assets
cpdctl project ...    # analytics projects
cpdctl space ...      # deployment spaces
cpdctl connection ... # data source connections (used by IKC + DataStage)
cpdctl datastage ...  # DataStage flows
cpdctl ml ...         # Watson Machine Learning (legacy ML deployments)
cpdctl job ...        # scheduled jobs
cpdctl pipeline ...   # Orchestration Pipelines
```

## 4. Link `cpdctl` to your `ibmcloud` session (no second login)

This is the cleanest path for **watsonx as a Service on IBM Cloud**:

```bash
cpdctl config profile set wx --ibmcloud
cpdctl config profile use wx
cpdctl config profile list
```

For **Cloud Pak for Data Software (on-prem / ROKS)** use a manual profile:

```bash
cpdctl config profile set cpd \
  --url   "https://cpd-cpd.apps.<cluster>.<domain>" \
  --username "$CPD_USERNAME" \
  --apikey   "$CPD_APIKEY"
cpdctl config profile use cpd
```

For **GovCloud (FedRAMP)**:

```bash
cpdctl config profile set govcloud \
  --url https://dai.ibmforusgov.com --apikey "$GOVCLOUD_APIKEY"
```

## 5. Get the IDs every later command needs

```bash
# IBM Cloud account
export IBM_ACCOUNT_ID=$(ibmcloud account show --output json | jq -r .account_id)

# Resource group GUID
export IBM_RG_ID=$(ibmcloud resource group "$IBM_RESOURCE_GROUP" --output json \
  | jq -r '.[0].id')

# COS instance + CRN (used by watsonx.data bucket registration)
export COS_INSTANCE_CRN=$(ibmcloud resource service-instance "$COS_INSTANCE_NAME" \
  --output json | jq -r '.[0].crn')

# watsonx.data instance GUID (REQUIRED for every cpdctl wx-data call)
export WX_DATA_INSTANCE_ID=$(ibmcloud resource service-instance "$WXD_INSTANCE_NAME" \
  --output json | jq -r '.[0].guid')
cpdctl config profile set wx --wx-data-instance-id "$WX_DATA_INSTANCE_ID"

# watsonx.ai (Watson Machine Learning) instance GUID
export WX_AI_INSTANCE_ID=$(ibmcloud resource service-instance "$WXAI_INSTANCE_NAME" \
  --output json | jq -r '.[0].guid')

# Default deployment space (create one if missing — see watsonx-ai/watsonx-ai.md)
export WX_SPACE_ID=$(cpdctl space list --output json \
  -j 'resources[0].metadata.id' --raw-output)
```

## 6. Service IDs, API keys, access groups (production)

Never automate with a personal user key. Bind everything to a **service ID**
inside an **access group**.

```bash
# Service ID for automation
ibmcloud iam service-id-create "sid-datafabric-ci" \
  --description "CI/CD for the data fabric"
export SID_CRN=$(ibmcloud iam service-id sid-datafabric-ci --output json | jq -r '.crn')

# API key for the service ID (store in your secret manager)
ibmcloud iam service-api-key-create "key-ci" sid-datafabric-ci \
  --description "CI key" --file ~/sid-ci.json

# Access group + policies
ibmcloud iam access-group-create ag-datafabric-admin
ibmcloud iam access-group-service-id-add ag-datafabric-admin sid-datafabric-ci

# Grant rights on the services that make up the fabric
for svc in cloud-object-storage lakehouse pm-20 \
           data-science-experience watsonx-governance dataconnect-cloud; do
  ibmcloud iam access-group-policy-create ag-datafabric-admin \
    --roles Editor,Manager --service-name "$svc"
done
```

Tip: `pm-20` is the IBM Cloud catalog name for Watson Machine Learning
(the engine behind watsonx.ai deployments). `lakehouse` is watsonx.data.

## 7. Trusted profiles (workload identity, no static keys)

Use this when the CLI runs inside Code Engine or an IKS pod and you don't
want to embed an API key.

```bash
ibmcloud iam trusted-profile-create tp-codeengine \
  --description "Workload identity for Code Engine"
# Bind the trusted profile to a compute identity (Code Engine project, IKS service-account, …)
# Then in the workload:
ibmcloud login --trusted-profile tp-codeengine --no-region
```

## 8. Secrets: where to keep `IBM_API_KEY`

- Local dev: 1Password / macOS keychain, sourced via `op read` or `security`.
- CI: GitHub Actions / GitLab CI **masked secret** named `IBM_API_KEY`.
- Runtime workloads: **IBM Cloud Secrets Manager** + trusted profile, or
  HashiCorp Vault. `cpdctl` supports Vault for secret resolution (see
  watsonx.data release notes — added in CPDCTL 1.8.x).

## 9. Troubleshooting

| Symptom | Fix |
|---|---|
| `BXNIM0408E ... API key could not be found` | Re-export `IBM_API_KEY`, confirm it's a *user* or *service-ID* key, not an HMAC pair. |
| `cpdctl` works locally but fails in CI with `401` | The CI shell never ran `ibmcloud login`. Add `ibmcloud login --apikey "$IBM_API_KEY" -r "$IBM_REGION"` before `cpdctl config profile set --ibmcloud`. |
| `cpdctl wx-data ... 404 instance not found` | `WX_DATA_INSTANCE_ID` not set, or set to a different region's instance. The instance GUID is region-scoped. |
| `Bucket registration test connection failed` | Use the **direct** endpoint, not the public one, if the COS bucket has "Public access: No". |
| `403 forbidden` calling watsonx.ai | The service ID needs the `DATABASE ROLE` equivalent — assign `Editor`+`Manager` on `pm-20` *and* `Reader` on the project/space. |
| `cpdctl asset ... requires --project-id` | All asset commands are scoped to a project, space, or catalog. Pass `--project-id`, `--space-id`, or `--catalog-id`. |

## 10. What's next

Once `cpdctl wx-data engine list` and `cpdctl project list` both succeed,
proceed to:

- [`watsonx-data/watsonx-data.md`](../watsonx-data/watsonx-data.md) — provision the lakehouse.
- [`knowledge-catalog/knowledge-catalog.md`](../knowledge-catalog/knowledge-catalog.md) — set up governance.
- [`watsonx-ai/watsonx-ai.md`](../watsonx-ai/watsonx-ai.md) — deploy foundation models.
- [`recipes.md`](../recipes.md) — end-to-end one-script greenfield.
