#!/usr/bin/env bash
# Stop the support stack. Volumes (and Kickstart data) are kept.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

cd "$SUPPORT_ROOT"
compose down
echo "Stopped. Volumes kept. Use bin/reset.sh to wipe and reseed."
