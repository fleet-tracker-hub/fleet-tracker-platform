#!/usr/bin/env bash
# Tear down the support stack, delete volumes, and start fresh (Kickstart reseeds).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

YES=0
for arg in "$@"; do
  case "$arg" in
    -y|--yes) YES=1 ;;
    -h|--help)
      cat <<EOF
Usage: $(basename "$0") [-y|--yes]

Stops FusionAuth/Postgres, deletes Docker volumes, then runs up again.
Kickstart only runs on an empty database, so this is how you reseed personas.

  -y, --yes   skip confirmation
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
  esac
done

if [[ "$YES" -ne 1 ]]; then
  cat <<EOF
This will run: docker compose down -v
All FusionAuth/Postgres data for this stack will be deleted, then the stack
will start again and Kickstart will recreate users and the Bravo app.
EOF
  read -r -p "Continue? [y/N] " reply
  if [[ ! "$reply" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 1
  fi
fi

cd "$SUPPORT_ROOT"
compose down -v
compose up -d
wait_for_fusionauth
print_endpoints
echo "Reset complete. Seeded personas are available again."
