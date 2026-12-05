#!/usr/bin/env bash
# Start local stack: FusionAuth support + backend + staff web (dispatch/map/staff-host).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RUN_DIR="${ROOT}/.run"
SUPPORT_UP="${ROOT}/services/support/bin/up.sh"
UPDATE_SOURCE="${ROOT}/bin/update-source.sh"
BACKEND_DIR="${ROOT}/source/backend"
WEB_DIR="${ROOT}/source/web"
API_BASE_URL="${API_BASE_URL:-http://127.0.0.1:18080}"
STAFF_HOST_URL="${STAFF_HOST_URL:-http://127.0.0.1:5200}"

DO_UPDATE=0
START_BACKEND=1
START_WEB=1

usage() {
  cat <<EOF
Usage: $(basename "$0") [--update] [--no-backend] [--no-web]

  --update       Clone/pull api-spec, backend, and web first
  --no-backend   Skip Spring backend
  --no-web       Skip staff web (dispatch + map + staff-host)

Logs / PIDs: ${RUN_DIR}/
EOF
}

for arg in "$@"; do
  case "$arg" in
    --update) DO_UPDATE=1 ;;
    --no-backend) START_BACKEND=0 ;;
    --no-web) START_WEB=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $arg" >&2; usage; exit 1 ;;
  esac
done

mkdir -p "$RUN_DIR"

is_up() {
  local url="$1"
  curl -sf -o /dev/null "$url"
}

wait_http() {
  local url="$1" label="$2" attempts="${3:-60}"
  local i
  echo "Waiting for ${label} at ${url} ..."
  for ((i = 1; i <= attempts; i++)); do
    if is_up "$url"; then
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

echo "== support (FusionAuth) =="
"$SUPPORT_UP"

if [[ "$START_BACKEND" -eq 1 ]]; then
  echo "== backend =="
  if [[ ! -d "$BACKEND_DIR" ]]; then
    echo "Missing source/backend. Run: ./bin/update-source.sh backend" >&2
    echo "Or re-run with --update." >&2
    exit 1
  fi
  if is_up "${API_BASE_URL}/v1/health"; then
    echo "Backend already up at ${API_BASE_URL}"
  else
    : >"${RUN_DIR}/backend.log"
    (
      cd "$BACKEND_DIR"
      ./bin/run.sh
    ) >>"${RUN_DIR}/backend.log" 2>&1 &
    echo $! >"${RUN_DIR}/backend.pid"
    wait_http "${API_BASE_URL}/v1/health" "backend" 90 || {
      echo "See ${RUN_DIR}/backend.log" >&2
      exit 1
    }
  fi
fi

if [[ "$START_WEB" -eq 1 ]]; then
  echo "== web (staff) =="
  if [[ ! -d "$WEB_DIR" ]]; then
    echo "Missing source/web. Run: ./bin/update-source.sh web" >&2
    echo "Or re-run with --update." >&2
    exit 1
  fi
  if [[ ! -d "$WEB_DIR/node_modules" ]]; then
    echo "npm install in source/web ..."
    (cd "$WEB_DIR" && npm install)
  fi
  if is_up "$STAFF_HOST_URL"; then
    echo "Staff host already up at ${STAFF_HOST_URL}"
  else
    : >"${RUN_DIR}/web.log"
    (
      cd "$WEB_DIR"
      if npm run | grep -qE '^  dev:staff'; then
        npm run dev:staff
      else
        npx nx run-many -t serve -p dispatch map staff-host
      fi
    ) >>"${RUN_DIR}/web.log" 2>&1 &
    echo $! >"${RUN_DIR}/web.pid"
    wait_http "$STAFF_HOST_URL" "staff-host" 90 || {
      echo "See ${RUN_DIR}/web.log" >&2
      exit 1
    }
  fi
fi

cat <<EOF

Stack is up.
  FusionAuth admin:  http://localhost:9011/admin
  Backend health:    ${API_BASE_URL}/v1/health
  Staff web:         ${STAFF_HOST_URL}

Stop with: ./bin/down.sh
EOF
