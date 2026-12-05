#!/usr/bin/env bash
# Stop support containers (volumes kept).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

compose stop db fusionauth 2>/dev/null || true
compose rm -f db fusionauth 2>/dev/null || true
echo "Stopped support-db / support-fusionauth. Volumes kept. Use bin/reset.sh to wipe and reseed."
