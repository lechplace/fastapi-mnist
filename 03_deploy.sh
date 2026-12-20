#!/usr/bin/env bash
# Wdraża usługę mnist-api na Cloud Run: Cloud Build buduje obraz z Dockerfile, Cloud Run go uruchamia.

# Bezpieczny tryb: przerwij skrypt przy pierwszym błędzie (-e), przy użyciu
# nieistniejącej zmiennej (-u) i przy błędzie w łańcuchu poleceń z | (-o pipefail).
set -euo pipefail

# Opcje (ukośnik \ na końcu linii znaczy: polecenie ciągnie się w następnej linii):
#   mnist-api                nazwa usługi w Cloud Run
#   --source .               zbuduj obraz z kodu w bieżącym katalogu; Docker na komputerze niepotrzebny
#   --region europe-west1    centrum danych w Belgii
#   --allow-unauthenticated  usługa publiczna: odpyta ją każdy, kto zna adres
#   --memory 1Gi --cpu 1     pamięć i procesor dla jednej kopii usługi; TensorFlow potrzebuje sporo pamięci
#   --min-instances 0        bez ruchu usługa się wyłącza i nie płacisz; pierwsze zapytanie czeka (zimny start)
#   --max-instances 10       najwyżej 10 kopii naraz: górna granica kosztów przy dużym ruchu
#   --timeout 60             zapytanie trwające dłużej niż 60 sekund zostanie przerwane
gcloud run deploy mnist-api \
    --source . \
    --region europe-west1 \
    --allow-unauthenticated \
    --memory 1Gi \
    --cpu 1 \
    --min-instances 0 \
    --max-instances 10 \
    --timeout 60
