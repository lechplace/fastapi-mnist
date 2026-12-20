#!/usr/bin/env bash
# Nadaje uprawnienia kontu serwisowemu, które buduje obraz przy `gcloud run deploy --source`.
# Projekt i jego numer odczytujemy z konfiguracji gcloud — nic nie trzeba wpisywać ręcznie.

# Bezpieczny tryb: przerwij skrypt przy pierwszym błędzie (-e), przy użyciu
# nieistniejącej zmiennej (-u) i przy błędzie w łańcuchu poleceń z | (-o pipefail).
set -euo pipefail

# $(...) wstawia do zmiennej wynik polecenia; 2>/dev/null ukrywa komunikaty gcloud o błędach.
PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
if [ -z "$PROJECT_ID" ]; then  # -z: tekst jest pusty, czyli projekt nie jest ustawiony
    echo "Brak ustawionego projektu. Uruchom najpierw: ./00_set_project.sh <PROJECT_ID>" >&2
    exit 1
fi
# Numer projektu (same cyfry) jest częścią adresu konta serwisowego.
# Gdy gcloud się nie uda, set -e przerwie skrypt tutaj, zanim użyjemy pustego numeru.
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format="value(projectNumber)")
COMPUTE_SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"

echo "Projekt: $PROJECT_ID (numer $PROJECT_NUMBER)"
echo "Konto serwisowe: $COMPUTE_SA"

# Domyślne konto serwisowe Compute (używane przez Cloud Build przy `run deploy --source`)
# na świeżym projekcie nie ma ról IAM — przez co build nie odczyta źródła z bucketu (błąd 403).
#   --member     komu nadajemy uprawnienie: konto serwisowe projektu
#   --role       rola „edytor”: szeroka, wystarczy na ćwiczenie (w firmie nadaje się węższe role)
#   --condition  None: uprawnienie bez warunków, np. bez daty wygaśnięcia
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:${COMPUTE_SA}" \
    --role="roles/editor" \
    --condition=None
