#!/usr/bin/env bash
# FL-1 acceptance demo against a running shipment-api (default http://localhost:18080).
set -euo pipefail

BASE_URL="${BASE_URL:-http://localhost:18080}"
ADMIN="00000000-0000-4000-a000-000000000001"
AVERY="00000000-0000-4000-a000-000000000002"
JORDAN="00000000-0000-4000-a000-000000000003"
SHIPMENT="shp_01JDEMO000000000000000001"
VEHICLE="veh_01JDEMO000000000000000001"

auth() { echo "Authorization: Bearer $1"; }

echo "== health =="
curl -sS "$BASE_URL/v1/health"
echo

echo "== dispatcher assigns Avery + vehicle =="
curl -sS -X POST "$BASE_URL/v1/shipments/$SHIPMENT/assignment" \
  -H "$(auth "$ADMIN")" \
  -H "Content-Type: application/json" \
  -d "{\"vehicleId\":\"$VEHICLE\",\"driverUserId\":\"$AVERY\",\"notes\":\"Priority stop\"}"
echo

echo "== Avery (assigned) GET shipment — expect 200 =="
curl -sS -o /tmp/fl1-avery-get.json -w "HTTP %{http_code}\n" \
  "$BASE_URL/v1/shipments/$SHIPMENT" \
  -H "$(auth "$AVERY")"
cat /tmp/fl1-avery-get.json
echo

echo "== Jordan (same role, not assigned) GET shipment — expect 403 =="
curl -sS -o /tmp/fl1-jordan-get.json -w "HTTP %{http_code}\n" \
  "$BASE_URL/v1/shipments/$SHIPMENT" \
  -H "$(auth "$JORDAN")"
cat /tmp/fl1-jordan-get.json
echo

echo "== Jordan arrive — expect 403 =="
curl -sS -o /tmp/fl1-jordan-arrive.json -w "HTTP %{http_code}\n" \
  -X POST "$BASE_URL/v1/shipments/$SHIPMENT/delivery-actions/arrive" \
  -H "$(auth "$JORDAN")"
cat /tmp/fl1-jordan-arrive.json
echo

echo "== Avery arrive — expect 200 =="
curl -sS -o /tmp/fl1-avery-arrive.json -w "HTTP %{http_code}\n" \
  -X POST "$BASE_URL/v1/shipments/$SHIPMENT/delivery-actions/arrive" \
  -H "$(auth "$AVERY")"
cat /tmp/fl1-avery-arrive.json
echo

echo "== Avery driver queue =="
curl -sS "$BASE_URL/v1/drivers/me/queue" -H "$(auth "$AVERY")"
echo

python3 - <<'PY'
import json
jordan=json.load(open("/tmp/fl1-jordan-get.json"))
assert jordan.get("status")==403 or jordan.get("reasonCode")=="NOT_ASSIGNED_DRIVER", jordan
# problem+json uses status field 403
assert jordan["status"]==403, jordan
assert jordan["reasonCode"]=="NOT_ASSIGNED_DRIVER", jordan
avery_arrive=json.load(open("/tmp/fl1-avery-arrive.json"))
assert avery_arrive["status"]=="arrived", avery_arrive
print("FL-1 acceptance checks passed.")
PY
