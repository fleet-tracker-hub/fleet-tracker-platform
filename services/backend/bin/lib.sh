#!/usr/bin/env bash
# Backend = Compose profile "backend" on project fleet-tracker → container be-api.

PLATFORM_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
COMPOSE=("${PLATFORM_ROOT}/bin/compose.sh" --profile backend)
API_BASE_URL="${API_BASE_URL:-http://127.0.0.1:18080}"

compose() {
  "${COMPOSE[@]}" "$@"
}

wait_for_backend() {
  local attempts="${1:-90}"
  local i
  echo "Waiting for be-api at ${API_BASE_URL}/v1/health ..."
  for ((i = 1; i <= attempts; i++)); do
    if curl -sf "${API_BASE_URL}/v1/health" >/dev/null; then
      echo "be-api is ready."
      return 0
    fi
    sleep 1
  done
  echo "Timed out waiting for be-api." >&2
  echo "Check: ./bin/compose.sh --profile backend logs --tail 80 backend" >&2
  return 1
}
