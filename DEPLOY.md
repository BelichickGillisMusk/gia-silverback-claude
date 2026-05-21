# Silverback Deployment Guide (Cloud Run + Cloudflare + Vertex AI path)

This repo is configured for static hosting on **Google Cloud Run** today, with a clean path to add a **Vertex AI-backed API** later.

## What this repo already includes
- `Dockerfile` + `nginx.conf` for a static nginx container on port `8080`
- `/healthz` health endpoint for Cloud Run
- Root redirect (`/`) to `silverback-homepage.html`
- `cloudbuild.yaml` CI/CD pipeline for build + push + deploy
- Optional Vercel fallback config (`vercel.json`)

---

## 1) One-time Google Cloud setup

```bash
export PROJECT_ID="YOUR_PROJECT_ID"
export REGION="us-central1"
export REPO="silverback-artifacts"

gcloud config set project "$PROJECT_ID"
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

gcloud artifacts repositories create "$REPO" \
  --repository-format=docker \
  --location="$REGION" \
  --description="Silverback site images" || true
```

---

## 2) Deploy to Cloud Run

### Option A: One command (recommended)
```bash
gcloud builds submit \
  --config cloudbuild.yaml \
  --substitutions=_REGION=$REGION,_REPO=$REPO,_IMAGE=silverback-homepage,_SERVICE=silverback-homepage
```

### Option B: Use helper script
```bash
./scripts/deploy_cloud_run.sh "$PROJECT_ID" "$REGION"
```

Get service URL:
```bash
gcloud run services describe silverback-homepage \
  --region "$REGION" \
  --format='value(status.url)'
```

---

## 3) Attach your custom domain

### Map domain in Cloud Run
```bash
gcloud beta run domain-mappings create \
  --service silverback-homepage \
  --domain YOUR_DOMAIN \
  --region "$REGION"
```

### Configure DNS in Cloudflare
After creating the mapping, Google provides DNS targets/records. Add those exact records in Cloudflare DNS.

Recommended:
- Proxy status: **DNS only** during first SSL issuance
- After certificate is active, you may enable Cloudflare proxy if desired

---

## 4) Post-deploy checks

```bash
curl -I https://YOUR_DOMAIN/
curl -I https://YOUR_DOMAIN/healthz
```

Expected:
- `/` -> redirect to `/silverback-homepage.html`
- `/healthz` -> `200 OK`

---

## 5) Vertex AI expansion plan (next step)

When ready for AI features:
1. Create a second Cloud Run service for backend APIs (e.g. `silverback-api`).
2. Build endpoints like `/api/intake-summary` that call Vertex AI.
3. Keep credentials in Secret Manager.
4. Route frontend API calls through Cloudflare or direct Cloud Run URL.
5. Add CORS + auth before exposing production endpoints.

---

## 6) Local test

```bash
docker build -t silverback-homepage .
docker run --rm -p 8080:8080 silverback-homepage
curl -i http://localhost:8080/
curl -i http://localhost:8080/healthz
```
