#!/usr/bin/env bash
# Start shipment-api on http://localhost:18080
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
exec mvn -q spring-boot:run
