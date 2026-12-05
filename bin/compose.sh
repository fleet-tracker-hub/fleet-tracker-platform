#!/usr/bin/env bash
# Always target the root fleet-tracker Compose project.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
ENV_FILE="${ROOT}/services/support/.env"
ARGS=()
if [[ -f "$ENV_FILE" ]]; then
  ARGS+=(--env-file "$ENV_FILE")
fi
exec docker compose "${ARGS[@]}" "$@"
