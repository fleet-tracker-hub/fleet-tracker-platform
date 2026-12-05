#!/usr/bin/env bash
# Start support-db + support-fusionauth under project fleet-tracker.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

compose up -d
wait_for_fusionauth
print_endpoints
