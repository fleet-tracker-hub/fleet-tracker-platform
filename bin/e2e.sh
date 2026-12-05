#!/usr/bin/env bash
# Boot backend (and optionally staff-host) then run platform Playwright e2e.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_DIR="${ROOT}/source/backend"
E2E_DIR="${ROOT}/e2e"
API_BASE_URL="${API_BASE_URL:-http://127.0.0.1:18080}"
STAFF_HOST_URL="${STAFF_HOST_URL:-http://127.0.0.1:5200}"
RUN_UI=0
API_ONLY=0

for arg in "$@"; do
  case "$arg" in
    --ui) RUN_UI=1 ;;
    --api-only) API_ONLY=1 ;;
    -h|--help)
      echo "Usage: $0 [--ui] [--api-only]"
      exit 0
      ;;
  esac
done

if [[ ! -d "$API_DIR" ]]; then
  echo "Missing source/backend. Run: ./bin/update-source.sh backend" >&2
  exit 1
fi

echo "== ensuring API on ${API_BASE_URL} =="
if ! curl -sf "${API_BASE_URL}/v1/health" >/dev/null; then
  echo "Starting fleet-tracker-backend..."
  (
    cd "$API_DIR"
    ./bin/run.sh
  ) >/tmp/fleet-tracker-backend-e2e.log 2>&1 &
  API_PID=$!
  cleanup() {
    if [[ -n "${API_PID:-}" ]] && kill -0 "$API_PID" 2>/dev/null; then
      kill "$API_PID" 2>/dev/null || true
    fi
  }
  trap cleanup EXIT
  for _ in $(seq 1 60); do
    if curl -sf "${API_BASE_URL}/v1/health" >/dev/null; then
      break
    fi
    sleep 1
  done
  curl -sf "${API_BASE_URL}/v1/health" >/dev/null || {
    echo "Backend failed to start. See /tmp/fleet-tracker-backend-e2e.log" >&2
    exit 1
  }
fi

cd "$E2E_DIR"
if [[ ! -d node_modules ]]; then
  npm install
  npx playwright install chromium
fi

export API_BASE_URL STAFF_HOST_URL
PROJECTS=(--project=api)
if [[ "$API_ONLY" -eq 0 ]]; then
  PROJECTS+=(--project=staff-ui)
fi
if [[ "$RUN_UI" -eq 1 ]]; then
  export E2E_UI=1
fi

echo "== playwright ${PROJECTS[*]} =="
npx playwright test "${PROJECTS[@]}"
echo "Report: ${E2E_DIR}/playwright-report/index.html"
