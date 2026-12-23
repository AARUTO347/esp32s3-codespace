#!/usr/bin/env bash
# Start OpenCode's shared service for Codespaces browser access.
# Usage:
#   OPENCODE_PASSWORD='<secret>' ./scripts/opencode-start.sh
#   OPENCODE_PASSWORD='<secret>' ./scripts/opencode-start.sh --remote
set -euo pipefail

PORT="${OPENCODE_PORT:-49374}"
PASSWORD="${OPENCODE_PASSWORD:?Set OPENCODE_PASSWORD to a long random secret}"

# Codespaces sets this when a forwarded port has a public URL.
# It is the exact origin (scheme + host) required for CORS.
if [[ -z "${CODESPACE_NAME:-}" ]]; then
  echo "ERROR: run this inside a GitHub Codespace (CODESPACE_NAME is unset)." >&2
  exit 1
fi
ORIGIN="https://${CODESPACE_NAME}-${PORT}.app.github.dev"

opencode service set hostname 0.0.0.0
opencode service set port "${PORT}"
opencode service set password "${PASSWORD}"
opencode service set cors "${ORIGIN}"
opencode service start

echo "OpenCode service: http://0.0.0.0:${PORT}"
echo "Allowed CORS origin: ${ORIGIN}"
echo "Health check: opencode api get /api/info"
echo
if [[ "${1:-}" == "--remote" ]]; then
  opencode pair --remote --url "${ORIGIN}"
else
  opencode pair --url "${ORIGIN}"
fi
