#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="${1:-}"
REGION="${2:-us-central1}"
REPO="silverback-artifacts"
IMAGE="silverback-homepage"
SERVICE="silverback-homepage"

if [[ -z "$PROJECT_ID" ]]; then
  echo "Usage: $0 <PROJECT_ID> [REGION]"
  exit 1
fi

gcloud config set project "$PROJECT_ID"
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

gcloud artifacts repositories create "$REPO" \
  --repository-format=docker \
  --location="$REGION" \
  --description="Silverback site images" || true

gcloud builds submit \
  --config cloudbuild.yaml \
  --substitutions=_REGION=$REGION,_REPO=$REPO,_IMAGE=$IMAGE,_SERVICE=$SERVICE

gcloud run services describe "$SERVICE" --region "$REGION" --format='value(status.url)'
