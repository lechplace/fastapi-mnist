#!/usr/bin/env bash
# Generuje requirements.txt (używany przez Dockerfile) z uv.lock — bez zależności deweloperskich.

# Bezpieczny tryb: przerwij skrypt przy pierwszym błędzie (-e), przy użyciu
# nieistniejącej zmiennej (-u) i przy błędzie w łańcuchu poleceń z | (-o pipefail).
set -euo pipefail

#   --no-hashes        bez sum kontrolnych pakietów: plik jest krótszy i czytelny
#   --no-emit-project  bez samego projektu, tylko jego zależności
#   --no-dev           bez bibliotek do notebooków (Jupyter, matplotlib, …): kontener ich nie potrzebuje
#   -o                 plik wynikowy
uv export --no-hashes --no-emit-project --no-dev -o requirements.txt
