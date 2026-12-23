#!/usr/bin/env bash
# Build the ESP-IDF firmware with parallelism capped for 2-core Codespaces.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JOBS="${IDF_BUILD_JOBS:-2}"

cd "${ROOT}/firmware"
echo "==> IDF_TARGET=${IDF_TARGET:-esp32s3}  jobs=${JOBS}"
idf.py -j "${JOBS}" build

echo "==> Checking ESP-IDF-Web build artifacts"
for f in build/flasher_args.json build/project_description.json; do
  if [[ -f "${f}" ]]; then
    echo "    OK  ${f}"
  else
    echo "    MISSING  ${f}" >&2
    exit 1
  fi
done
echo "==> Ready for ESP-IDF-Web Flash / Monitor in VS Code Web."
