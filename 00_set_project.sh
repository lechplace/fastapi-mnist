#!/usr/bin/env bash
# Ustawia projekt GCP, na którym działają kolejne polecenia gcloud.
# Użycie: ./00_set_project.sh <PROJECT_ID>

# Bezpieczny tryb: przerwij skrypt przy pierwszym błędzie (-e), przy użyciu
# nieistniejącej zmiennej (-u) i przy błędzie w łańcuchu poleceń z | (-o pipefail).
set -euo pipefail

# PROJECT_ID z pierwszego argumentu skryptu; bez argumentu ze zmiennej PROJECT_ID;
# bez obu: pusty tekst (":-" podaje wartość zastępczą, więc -u nie przerwie skryptu).
PROJECT_ID="${1:-${PROJECT_ID:-}}"
if [ -z "$PROJECT_ID" ]; then  # -z: tekst jest pusty
    echo "Użycie: ./00_set_project.sh <PROJECT_ID>" >&2  # >&2: komunikat jako błąd
    exit 1  # kod 1: skrypt zakończył się błędem
fi

# Zapisz projekt w konfiguracji gcloud: kolejne polecenia nie potrzebują opcji --project.
gcloud config set project "$PROJECT_ID"
