#!/usr/bin/env bash
# Wdraża usługę mnist-api na Cloud Run: Cloud Build buduje obraz z Dockerfile, Cloud Run go uruchamia.
set -euo pipefail

gcloud run deploy mnist-api \
    --source . \
    --region europe-west1 \
    --allow-unauthenticated \
    --memory 1Gi \
    --cpu 1 \
    --min-instances 0 \
    --max-instances 10 \
    --timeout 60
