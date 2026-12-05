#!/usr/bin/env bash
# Build/start be-api under project fleet-tracker.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

if [[ ! -d "${PLATFORM_ROOT}/source/backend" ]]; then
  echo "Missing source/backend. Run: ./bin/update-source.sh backend" >&2
  exit 1
fi
if [[ ! -f "${PLATFORM_ROOT}/source/api-spec/openapi.yaml" ]]; then
  echo "Missing source/api-spec. Run: ./bin/update-source.sh api-spec" >&2
  exit 1
fi

compose up -d --build
wait_for_backend
echo "API: ${API_BASE_URL}/v1/health (container be-api)"
