#!/usr/bin/env bash
# Generuje requirements.txt (używany przez Dockerfile) z uv.lock — bez zależności deweloperskich.
set -euo pipefail

uv export --no-hashes --no-emit-project --no-dev -o requirements.txt
