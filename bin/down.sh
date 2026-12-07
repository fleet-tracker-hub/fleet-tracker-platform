#!/usr/bin/env bash
# Stop fleet-tracker Compose services (optionally keep some profiles).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE=("${ROOT}/bin/compose.sh")

STOP_SUPPORT=1
STOP_BACKEND=1
STOP_WEB=1

usage() {
  cat <<EOF
Usage: $(basename "$0") [--keep-support] [--keep-backend] [--keep-web]

  Stops containers in project fleet-tracker.
  Use --keep-* to leave a profile running.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --keep-support) STOP_SUPPORT=0 ;;
    --keep-backend) STOP_BACKEND=0 ;;
    --keep-web) STOP_WEB=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $arg" >&2; usage; exit 1 ;;
  esac
done

# Always tear down selected services by name (works even if profile inactive).
SERVICES=()
[[ "$STOP_SUPPORT" -eq 1 ]] && SERVICES+=(db fusionauth)
[[ "$STOP_BACKEND" -eq 1 ]] && SERVICES+=(backend)
[[ "$STOP_WEB" -eq 1 ]] && SERVICES+=(web web-dev)

if [[ ${#SERVICES[@]} -eq 0 ]]; then
  echo "Nothing to stop (all --keep-* set)."
  exit 0
fi

echo "== fleet-tracker stop: ${SERVICES[*]} =="
# Profiles must be enabled for compose to know about the services when stopping.
PROFILES=(--profile support --profile backend --profile web --profile web-dev)
"${COMPOSE[@]}" "${PROFILES[@]}" stop "${SERVICES[@]}" 2>/dev/null || true
"${COMPOSE[@]}" "${PROFILES[@]}" rm -f "${SERVICES[@]}" 2>/dev/null || true

# If everything is stopping, also bring the project down cleanly.
if [[ "$STOP_SUPPORT" -eq 1 && "$STOP_BACKEND" -eq 1 && "$STOP_WEB" -eq 1 ]]; then
  "${COMPOSE[@]}" "${PROFILES[@]}" down --remove-orphans 2>/dev/null || true
fi

echo "Done."
