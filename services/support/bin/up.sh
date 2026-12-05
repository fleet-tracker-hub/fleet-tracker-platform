#!/usr/bin/env bash
# Start the local FusionAuth + Postgres support stack.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

cd "$SUPPORT_ROOT"
compose up -d
wait_for_fusionauth
print_endpoints
