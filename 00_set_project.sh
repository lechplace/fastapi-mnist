#!/usr/bin/env bash
# Ustawia projekt GCP, na którym działają kolejne polecenia gcloud.
# Użycie: ./00_set_project.sh <PROJECT_ID>
set -euo pipefail

PROJECT_ID="${1:-${PROJECT_ID:-}}"
if [ -z "$PROJECT_ID" ]; then
    echo "Użycie: ./00_set_project.sh <PROJECT_ID>" >&2
    exit 1
fi

gcloud config set project "$PROJECT_ID"
