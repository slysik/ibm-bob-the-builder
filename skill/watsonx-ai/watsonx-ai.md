# watsonx.ai — Foundation Models, Prompts, RAG, Tuning, Governance

watsonx.ai is the **reasoning plane** of the data fabric. It hosts foundation
models (IBM Granite + curated third-party + your own), exposes them through
the **Prompt Lab** UI / REST `text/generation` API / `cpdctl wx-ai`, and
captures every interaction in **watsonx.governance** factsheets.

## 1. Provision

`pm-20` is the IBM Cloud catalog name for **Watson Machine Learning** — the
service plane underneath every watsonx.ai deployment.

```bash
ibmcloud resource service-instance-create "$WXAI_INSTANCE_NAME" \
  pm-20 v2-standard "$IBM_REGION" \
  -g "$IBM_RESOURCE_GROUP"

export WX_AI_INSTANCE_ID=$(ibmcloud resource service-instance "$WXAI_INSTANCE_NAME" \
  --output json | jq -r '.[0].guid')
export WX_AI_INSTANCE_CRN=$(ibmcloud resource service-instance "$WXAI_INSTANCE_NAME" \
  --output json | jq -r '.[0].crn')
```

Bind WML to a **deployment space** (created in IKC step):

```bash
curl -X PATCH "https://api.dataplatform.cloud.ibm.com/v2/spaces/$SPACE_ID" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '[{"op":"add","path":"/compute","value":[{
    "name":"wxai-prod","crn":"'"$WX_AI_INSTANCE_CRN"'"
  }]}]'
```

## 2. Deployment methods (pick the right one)

| Method | When | Billed by |
|---|---|---|
| **Provided foundation models** | Standard tasks (chat, summarize, classify) on IBM-curated models like `ibm/granite-3-8b-instruct`, `meta-llama/llama-3-3-70b-instruct`. | Tokens used |
| **Deploy-on-demand** | Need dedicated capacity, no rate limits, but still IBM-curated. | Hour deployed |
| **Custom foundation model** | Bring your own GGUF/HF weights. | Hour deployed |
| **Fine-tuned model** | Started from a provided model + your data in Tuning Studio. | Training CUH + inference tokens |

## 3. Inference a provided model from the CLI

### 3a. Generate a Bearer token (one-liner)

```bash
export IAM_TOKEN=$(curl -s -X POST https://iam.cloud.ibm.com/identity/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=urn:ibm:params:oauth:grant-type:apikey&apikey=$IBM_API_KEY" \
  | jq -r .access_token)
```

### 3b. Single-shot `text/generation`

```bash
curl -X POST "https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/text/generation?version=2024-05-29" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_id":"ibm/granite-3-8b-instruct",
    "project_id":"'"$PROJECT_ID"'",
    "input":"Summarize: <policy text>",
    "parameters":{"decoding_method":"greedy","max_new_tokens":400,"temperature":0.1}
  }'
```

Use `--data-binary @prompt.json` to keep prompts in source control instead
of shell strings — this is the "every Cortex call wrapped in a UDF"
equivalent for watsonx.ai.

### 3c. Chat (`text/chat`, for instruct/chat models)

```bash
curl -X POST "https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/text/chat?version=2024-05-29" \
  -H "Authorization: Bearer $IAM_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "model_id":"meta-llama/llama-3-3-70b-instruct",
    "project_id":"'"$PROJECT_ID"'",
    "messages":[
      {"role":"system","content":"You are a careful financial-policy analyst."},
      {"role":"user","content":"What is the cancellation window in policy A1?"}
    ],
    "max_tokens":400
  }'
```

## 4. Prompt template as a deployable asset (prompt-ops)

A *prompt template* lives in a project, gets versioned, and is promoted to a
deployment space — just like any other ML asset. This is the watsonx
equivalent of a Cortex prompt UDF.

```bash
# Create a prompt template asset
cat > /tmp/prompt.json <<'EOF'
{
  "name": "summarize-finance-policy",
  "task_id": "summarization",
  "model_id": "ibm/granite-3-8b-instruct",
  "input": "Summarize the following policy in <= 3 sentences:\n{{policy}}",
  "model_parameters": {"decoding_method": "greedy", "max_new_tokens": 200},
  "model_version": {"number": "1.0.0"}
}
EOF

cpdctl asset create --type-name wx_prompt --project-id "$PROJECT_ID" \
  --file /tmp/prompt.json

# Promote + deploy it
cpdctl wx-ai deployment create \
  --name "summarize-finance-policy-prod" \
  --asset-id "$PROMPT_ASSET_ID" \
  --space-id "$SPACE_ID" \
  --hardware-spec-name S
```

Call the deployed prompt template:

```bash
curl -X POST "https://${IBM_REGION}.ml.cloud.ibm.com/ml/v1/deployments/${DEPLOYMENT_ID}/text/generation?version=2024-05-29" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{"parameters":{"prompt_variables":{"policy":"<text>"}}}'
```

## 5. RAG: Milvus on watsonx.data + watsonx.ai

```text
docs → Document AI / Docling → chunk → EMBED → Milvus collection
                                                       │
            user question ─▶ EMBED ─▶ vector search ───┤
                                                       ▼
                                           watsonx.ai text/chat (Granite, Llama, …)
```

### 5a. Provision Milvus inside watsonx.data (one-time)

```bash
cpdctl wx-data service create \
  --service-display-name milvus_rag --service-type milvus --service-size small
```

### 5b. Embed + upsert (Python, runs in a Project notebook or Code Engine job)

```python
from ibm_watsonx_ai import APIClient, Credentials
from ibm_watsonx_ai.foundation_models import Embeddings
from pymilvus import connections, Collection, FieldSchema, CollectionSchema, DataType

creds = Credentials(url=f"https://{IBM_REGION}.ml.cloud.ibm.com", api_key=IBM_API_KEY)
client = APIClient(creds, project_id=PROJECT_ID)

emb = Embeddings(model_id="ibm/slate-125m-english-rtrvr",
                 credentials=creds, project_id=PROJECT_ID)
vectors = emb.embed_documents(["chunk 1", "chunk 2", ...])  # 768-d

connections.connect(uri=MILVUS_URI, token=f"ibmlhapikey_{IBM_ACCOUNT_ID}:{IBM_API_KEY}")
col = Collection("policy_kb")
col.insert([ids, vectors, texts, sources])
col.load()
```

### 5c. Retrieve + generate

```python
from pymilvus import Collection
hits = Collection("policy_kb").search(
    data=[emb.embed_query("what is the cancellation window?")],
    anns_field="vector", param={"metric_type":"COSINE"}, limit=5
)
context = "\n---\n".join(h.entity.get("text") for h in hits[0])

from ibm_watsonx_ai.foundation_models import ModelInference
mdl = ModelInference(model_id="ibm/granite-3-8b-instruct",
                     credentials=creds, project_id=PROJECT_ID)
print(mdl.generate_text(prompt=f"Use context to answer.\n\n{context}\n\nQ: ..."))
```

### 5d. Hybrid search

Milvus 2.5 supports **dense + sparse** hybrid search and BGE-M3 embeddings —
useful when keyword precision matters (policy IDs, ticker symbols).

## 6. Custom foundation model (BYO weights)

```bash
# 1. Upload the model archive to COS
ibmcloud cos object-put --bucket wxai-models --key granite-finetuned.tar.gz \
  --body ./granite-finetuned.tar.gz

# 2. Register as a content asset in the project
cpdctl asset create --type-name wml_model --project-id "$PROJECT_ID" \
  --file ./model-manifest.json

# 3. Deploy on dedicated hardware
cpdctl wx-ai deployment create \
  --name granite-fin-custom-prod \
  --asset-id "$MODEL_ASSET_ID" \
  --space-id "$SPACE_ID" \
  --hardware-spec-name L_GPU_A100  # or H100 in supported regions
```

## 7. Fine-tuning (Tuning Studio / programmatic)

```python
from ibm_watsonx_ai.foundation_models.tune import TuneExperiment

exp = TuneExperiment(creds, project_id=PROJECT_ID)
runner = exp.prompt_tuner(
    name="granite-fin-pt",
    base_model="ibm/granite-3-8b-instruct",
    task_id="classification",
    accumulate_steps=16, batch_size=8, learning_rate=0.3,
    num_epochs=10, verbalizer="{{input}} \n class: {{output}}",
)
run = runner.run(training_data_references=[{
    "type":"connection_asset",
    "connection":{"id": COS_CONN_ID},
    "location":{"bucket":"wxai-tuning","file_name":"train.jsonl"}
}])
print(run.get_run_status())
```

## 8. watsonx.governance / factsheets

Every deployment auto-creates an **AI factsheet**: training data refs,
prompts, evaluation metrics, drift, bias, and the **IKC catalog asset IDs**
the model touched. Wire it on:

```bash
curl -X POST "https://api.aiopenscale.cloud.ibm.com/openscale/v2/data_marts" \
  -H "Authorization: Bearer $IAM_TOKEN" -H "Content-Type: application/json" \
  -d '{
    "service_instance_crn":"'"$WX_AI_INSTANCE_CRN"'",
    "ikc_instance_id":"'"$IKC_INSTANCE_ID"'"
  }'
```

Monitors you'll want enabled per deployment: `quality`, `fairness`, `drift`,
`generative_ai_quality` (hallucination/toxicity/PII leak), `explainability`.

## 9. AI guardrails (recommended for every prod deployment)

watsonx.ai exposes built-in guardrails via the `moderations` parameter:

```json
"moderations": {
  "hap":   {"input": {"enabled": true, "threshold": 0.5},
            "output": {"enabled": true, "threshold": 0.5}},
  "pii":   {"input": {"enabled": true, "threshold": 0.5},
            "output": {"enabled": true, "threshold": 0.5,
                       "mask": {"remove_entity_value": true}}}
}
```

Use this *in addition to* IKC column masking — IKC stops PII reaching the
prompt; guardrails stop PII leaking back out.

## 10. Common errors

| Symptom | Fix |
|---|---|
| `404 project_id not found` | The space/project lives in a different region. Match `$IBM_REGION`. |
| `403 not entitled to model_id` | The provided model isn't in your plan's region. Check `GET /ml/v1/foundation_model_specs`. |
| `Tokenizer file missing` on custom model | The archive must include `tokenizer.json` + `tokenizer_config.json` at the root. |
| `RateLimit on /text/generation` | Switch to a deploy-on-demand or a custom-deployed model. |

## 11. Where next

- One-script end-to-end RAG over governed Iceberg → `../recipes.md`
- Pair with watsonx.data Milvus for vectors → `../watsonx-data/watsonx-data.md`
- Track lineage from data → model → prompt → `../knowledge-catalog/knowledge-catalog.md`
