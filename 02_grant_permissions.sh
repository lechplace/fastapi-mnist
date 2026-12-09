#!/usr/bin/env bash
# Nadaje uprawnienia kontu serwisowemu, które buduje obraz przy `gcloud run deploy --source`.
# Projekt i jego numer odczytujemy z konfiguracji gcloud — nic nie trzeba wpisywać ręcznie.
set -euo pipefail

PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
if [ -z "$PROJECT_ID" ]; then
    echo "Brak ustawionego projektu. Uruchom najpierw: ./00_set_project.sh <PROJECT_ID>" >&2
    exit 1
fi
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format="value(projectNumber)")
COMPUTE_SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"

echo "Projekt: $PROJECT_ID (numer $PROJECT_NUMBER)"
echo "Konto serwisowe: $COMPUTE_SA"

# Domyślne konto serwisowe Compute (używane przez Cloud Build przy `run deploy --source`)
# na świeżym projekcie nie ma ról IAM — przez co build nie odczyta źródła z bucketu (błąd 403).
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:${COMPUTE_SA}" \
    --role="roles/editor" \
    --condition=None
