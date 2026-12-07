#!/usr/bin/env bash
# Start fleet-tracker Compose profiles: support, backend, web (default: all).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE=("${ROOT}/bin/compose.sh")
UPDATE_SOURCE="${ROOT}/bin/update-source.sh"
API_BASE_URL="${API_BASE_URL:-http://127.0.0.1:18080}"
STAFF_HOST_URL="${STAFF_HOST_URL:-http://127.0.0.1:5200}"
FA_STATUS_URL="${FUSIONAUTH_STATUS_URL:-http://localhost:9011/api/status}"

DO_UPDATE=0
START_SUPPORT=1
START_BACKEND=1
START_WEB=1
START_WEB_DEV=0

usage() {
  cat <<EOF
Usage: $(basename "$0") [--update] [--only support|backend|web|web-dev] [--no-support] [--no-backend] [--no-web]

  Project: fleet-tracker
  Containers: support-db, support-fusionauth, be-api, web-staff
  (--only web-dev starts web-staff-dev, Vite with hot reload, instead of web-staff)

  --update              Clone/pull api-spec, backend, web first
  --only <profile>      Start only that profile
  --no-support          Skip support-db / support-fusionauth
  --no-backend          Skip be-api
  --no-web              Skip web-staff

Stop with: ./bin/down.sh
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --update) DO_UPDATE=1 ;;
    --only)
      shift
      [[ $# -gt 0 ]] || { echo "--only needs support|backend|web|web-dev" >&2; exit 1; }
      START_SUPPORT=0
      START_BACKEND=0
      START_WEB=0
      case "$1" in
        support) START_SUPPORT=1 ;;
        backend) START_BACKEND=1 ;;
        web) START_WEB=1 ;;
        web-dev) START_WEB_DEV=1 ;;
        *) echo "Unknown profile: $1" >&2; usage; exit 1 ;;
      esac
      ;;
    --no-support) START_SUPPORT=0 ;;
    --no-backend) START_BACKEND=0 ;;
    --no-web) START_WEB=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1" >&2; usage; exit 1 ;;
  esac
  shift
done

wait_http() {
  local url="$1" label="$2" attempts="${3:-90}"
  local i
  echo "Waiting for ${label} at ${url} ..."
  for ((i = 1; i <= attempts; i++)); do
    if curl -sf -o /dev/null "$url"; then
      echo "${label} is ready."
      return 0
    fi
    sleep 1
  done
  echo "Timed out waiting for ${label}." >&2
  return 1
}

if [[ "$DO_UPDATE" -eq 1 ]]; then
  echo "== update sources =="
  "$UPDATE_SOURCE" api-spec backend web
fi

PROFILES=()
[[ "$START_SUPPORT" -eq 1 ]] && PROFILES+=(--profile support)
[[ "$START_BACKEND" -eq 1 ]] && PROFILES+=(--profile backend)
[[ "$START_WEB" -eq 1 ]] && PROFILES+=(--profile web)
[[ "$START_WEB_DEV" -eq 1 ]] && PROFILES+=(--profile web-dev)

if [[ ${#PROFILES[@]} -eq 0 ]]; then
  echo "Nothing to start (all profiles disabled)." >&2
  exit 1
fi

if [[ "$START_BACKEND" -eq 1 && ! -d "$ROOT/source/backend" ]]; then
  echo "Missing source/backend. Run: ./bin/update-source.sh backend" >&2
  exit 1
fi
if [[ "$START_BACKEND" -eq 1 && ! -f "$ROOT/source/api-spec/openapi.yaml" ]]; then
  echo "Missing source/api-spec. Run: ./bin/update-source.sh api-spec" >&2
  exit 1
fi
if [[ ( "$START_WEB" -eq 1 || "$START_WEB_DEV" -eq 1 ) && ! -d "$ROOT/source/web" ]]; then
  echo "Missing source/web. Run: ./bin/update-source.sh web" >&2
  exit 1
fi

echo "== fleet-tracker up ${PROFILES[*]} =="
BUILD_ARGS=()
# backend and web are built from source/*, so rebuild to pick up pulled changes
# (Docker's layer cache makes this fast when nothing changed).
[[ "$START_BACKEND" -eq 1 || "$START_WEB" -eq 1 || "$START_WEB_DEV" -eq 1 ]] && BUILD_ARGS+=(--build)
"${COMPOSE[@]}" "${PROFILES[@]}" up -d "${BUILD_ARGS[@]}"

[[ "$START_SUPPORT" -eq 1 ]] && wait_http "$FA_STATUS_URL" "support-fusionauth" 120
[[ "$START_BACKEND" -eq 1 ]] && wait_http "${API_BASE_URL}/v1/health" "be-api" 120
[[ "$START_WEB" -eq 1 || "$START_WEB_DEV" -eq 1 ]] && wait_http "$STAFF_HOST_URL" "web-staff" 180

cat <<EOF

fleet-tracker is up.
  support-fusionauth:  http://localhost:9011/admin
  be-api:              ${API_BASE_URL}/v1/health
  web-staff:           ${STAFF_HOST_URL}

Stop: ./bin/down.sh
EOF
