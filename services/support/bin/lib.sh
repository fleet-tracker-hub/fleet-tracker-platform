#!/usr/bin/env bash
# Support stack = Compose profile "support" on project fleet-tracker.

PLATFORM_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
COMPOSE=("${PLATFORM_ROOT}/bin/compose.sh" --profile support)
STATUS_URL="${FUSIONAUTH_STATUS_URL:-http://localhost:9011/api/status}"
ADMIN_URL="${FUSIONAUTH_ADMIN_URL:-http://localhost:9011/admin}"

compose() {
  "${COMPOSE[@]}" "$@"
}

wait_for_fusionauth() {
  local attempts="${1:-60}"
  local i code
  echo "Waiting for FusionAuth at $STATUS_URL ..."
  for ((i = 1; i <= attempts; i++)); do
    code="$(curl -s -o /dev/null -w "%{http_code}" "$STATUS_URL" || true)"
    if [[ "$code" == "200" ]]; then
      echo "FusionAuth is ready (HTTP 200)."
      return 0
    fi
    sleep 2
  done
  echo "Timed out waiting for FusionAuth (last HTTP ${code:-none})." >&2
  echo "Check: ./bin/compose.sh --profile support logs --tail 80 fusionauth" >&2
  return 1
}

print_endpoints() {
  cat <<EOF
Admin UI:  $ADMIN_URL
Status:    $STATUS_URL
Containers: support-db, support-fusionauth
Personas:  see repo README or docs/fusionauth-oauth-primer.md
EOF
}
