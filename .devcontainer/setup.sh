#!/usr/bin/env bash
# Option A: default Codespaces base image (free storage layer) + on-demand ESP-IDF.
# Installs ONE target toolchain only. Change IDF_TARGET / IDF_VERSION in devcontainer.json.
set -euo pipefail

IDF_TARGET="${IDF_TARGET:-esp32s3}"
IDF_VERSION="${IDF_VERSION:-v5.4.2}"
ESP_DIR="${HOME}/.espressif"

echo "==> [1/4] System prerequisites"
sudo apt-get update -qq
sudo apt-get install -y -qq git cmake ninja-build ccache \
  libffi-dev libssl-dev libusb-1.0-0-dev libudev-dev \
  python3 python3-venv python3-pip python3-dev curl

echo "==> [2/4] ESP-IDF Installation Manager (EIM)"
if ! command -v eim >/dev/null 2>&1; then
  echo "deb [trusted=yes] https://dl.espressif.com/dl/eim/apt/ stable main" \
    | sudo tee /etc/apt/sources.list.d/espressif.list >/dev/null
  sudo apt-get update -qq
  sudo apt-get install -y -qq eim-cli
fi

mkdir -p "${ESP_DIR}"
if ! eim list 2>/dev/null | grep -q "${IDF_VERSION}"; then
  # Single target + cleanup keeps download cache out of the 15 GB-month quota.
  eim install \
    -i "${IDF_VERSION}" \
    -t "${IDF_TARGET}" \
    -p "${ESP_DIR}" \
    --cleanup \
    --skip-components-download \
    --do-not-track true
fi
eim select "${IDF_VERSION}"

echo "==> [3/4] Activate ESP-IDF in bash sessions"
ACTIVATE_SCRIPT=$(find "${ESP_DIR}" -maxdepth 3 -name 'activate_idf_*.sh' 2>/dev/null | head -n 1 || true)
if [[ -n "${ACTIVATE_SCRIPT}" ]]; then
  LINE="source \"${ACTIVATE_SCRIPT}\" >/dev/null 2>&1"
  grep -Fq "${LINE}" "${HOME}/.bashrc" || echo "${LINE}" >> "${HOME}/.bashrc"
fi

echo "==> [4/4] OpenCode CLI + data directory"
if ! command -v opencode >/dev/null 2>&1; then
  curl -fsSL https://opencode.ai/install | bash
fi
mkdir -p "${HOME}/.local/share/opencode" "${HOME}/.config/opencode" \
  "$(dirname "${OPENCODE_DB:-${HOME}/.local/share/opencode/opencode.db}")"

echo "==> Done. ESP-IDF target=${IDF_TARGET} version=${IDF_VERSION}"
echo "    New shells activate ESP-IDF automatically."
echo "    Run ./scripts/opencode-start.sh to expose the web UI."
