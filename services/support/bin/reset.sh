#!/usr/bin/env bash
# Wipe FusionAuth volumes and reseed Kickstart under fleet-tracker.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

if [[ "${1:-}" != "-y" ]]; then
  read -r -p "Delete fleet-tracker DB volumes and reseed FusionAuth? [y/N] " ans
  [[ "$ans" == "y" || "$ans" == "Y" ]] || exit 0
fi

compose down -v --remove-orphans 2>/dev/null || true
# Only remove support volumes by name if still present
docker volume rm fleet-tracker_db_data fleet-tracker_fusionauth_config 2>/dev/null || true
compose up -d
wait_for_fusionauth
print_endpoints
