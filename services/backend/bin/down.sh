#!/usr/bin/env bash
# Stop be-api.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

compose stop backend 2>/dev/null || true
compose rm -f backend 2>/dev/null || true
echo "Stopped be-api."
