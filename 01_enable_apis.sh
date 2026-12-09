#!/usr/bin/env bash
# Włącza usługi potrzebne do wdrożenia z kodu źródłowego na Cloud Run.
set -euo pipefail

gcloud services enable \
    run.googleapis.com \
    cloudbuild.googleapis.com \
    artifactregistry.googleapis.com
