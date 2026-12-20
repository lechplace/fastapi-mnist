#!/usr/bin/env bash
# Włącza usługi potrzebne do wdrożenia z kodu źródłowego na Cloud Run.

# Bezpieczny tryb: przerwij skrypt przy pierwszym błędzie (-e), przy użyciu
# nieistniejącej zmiennej (-u) i przy błędzie w łańcuchu poleceń z | (-o pipefail).
set -euo pipefail

# Usługi (API) włączamy w bieżącym projekcie, tym z gcloud config.
# Ukośnik \ na końcu linii znaczy: polecenie ciągnie się w następnej linii.
#   run.googleapis.com               Cloud Run: uruchamia kontener z usługą
#   cloudbuild.googleapis.com        Cloud Build: buduje obraz kontenera z Dockerfile
#   artifactregistry.googleapis.com  Artifact Registry: przechowuje zbudowane obrazy
gcloud services enable \
    run.googleapis.com \
    cloudbuild.googleapis.com \
    artifactregistry.googleapis.com
