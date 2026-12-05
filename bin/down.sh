#!/usr/bin/env bash
# Stop processes started by bin/up.sh (backend + web). Stops FusionAuth support stack too.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
RUN_DIR="${ROOT}/.run"
SUPPORT_DOWN="${ROOT}/services/support/bin/down.sh"
STOP_SUPPORT=1

usage() {
  cat <<EOF
Usage: $(basename "$0") [--keep-support]

  --keep-support   Leave FusionAuth / Postgres running
EOF
}

for arg in "$@"; do
  case "$arg" in
    --keep-support) STOP_SUPPORT=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $arg" >&2; usage; exit 1 ;;
  esac
done

kill_pidfile() {
  local name="$1"
  local pidfile="${RUN_DIR}/${name}.pid"
  if [[ -f "$pidfile" ]]; then
    local pid
    pid="$(cat "$pidfile")"
    if kill -0 "$pid" 2>/dev/null; then
      echo "Stopping ${name} (pid ${pid}) ..."
      # Process group: up.sh backgrounds a shell that may spawn mvn/nx children
      kill "$pid" 2>/dev/null || true
      # Best-effort children on same tree
      pkill -P "$pid" 2>/dev/null || true
      sleep 1
      kill -9 "$pid" 2>/dev/null || true
    fi
    rm -f "$pidfile"
  else
    echo "No ${name}.pid under .run/ (already stopped?)"
  fi
}

kill_pidfile backend
kill_pidfile web

# nx/vite sometimes leave listeners if the parent shell died first
for port in 18080 5100 5101 5102 5200; do
  if command -v lsof >/dev/null 2>&1; then
    pids="$(lsof -tiTCP:"$port" -sTCP:LISTEN 2>/dev/null || true)"
    if [[ -n "${pids}" ]]; then
      echo "Freeing port ${port}: ${pids}"
      # shellcheck disable=SC2086
      kill ${pids} 2>/dev/null || true
    fi
  fi
done

if [[ "$STOP_SUPPORT" -eq 1 ]]; then
  echo "== support down =="
  "$SUPPORT_DOWN"
fi

echo "Done."
