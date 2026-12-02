# shipment-api (FL-1)

Java **25** / Spring Boot **3.5** / Maven service for shipment assignment and the driver queue.

**Acceptance:** after a dispatcher assigns a driver + vehicle, a second driver with the same role cannot **GET** or **update** that shipment by id (HTTP 403, `NOT_ASSIGNED_DRIVER`).

## Run

```bash
./bin/run.sh
# or: mvn spring-boot:run
```

API: http://localhost:18080

## Auth (local demo)

```http
Authorization: Bearer <user-uuid>
```

| Persona | Bearer token (user id) | Role |
| --- | --- | --- |
| Alex Admin (dispatcher) | `00000000-0000-4000-a000-000000000001` | admin |
| Avery (assigned driver) | `00000000-0000-4000-a000-000000000002` | member |
| Jordan (other driver) | `00000000-0000-4000-a000-000000000003` | member |

Seeded shipments: `shp_01JDEMO000000000000000001`, `shp_01JDEMO000000000000000002`.

## FL-1 demo script

With the API running:

```bash
./bin/demo-fl1.sh
```

## Curl (manual)

```bash
BASE=http://localhost:18080
ADMIN=00000000-0000-4000-a000-000000000001
AVERY=00000000-0000-4000-a000-000000000002
JORDAN=00000000-0000-4000-a000-000000000003
SHIP=shp_01JDEMO000000000000000001

# Assign
curl -sS -X POST "$BASE/v1/shipments/$SHIP/assignment" \
  -H "Authorization: Bearer $ADMIN" -H "Content-Type: application/json" \
  -d '{"vehicleId":"veh_01JDEMO000000000000000001","driverUserId":"'"$AVERY"'"}'

# Assigned driver — 200
curl -sS "$BASE/v1/shipments/$SHIP" -H "Authorization: Bearer $AVERY"

# Second driver — 403
curl -sS "$BASE/v1/shipments/$SHIP" -H "Authorization: Bearer $JORDAN"

# Second driver update — 403
curl -sS -X POST "$BASE/v1/shipments/$SHIP/delivery-actions/arrive" \
  -H "Authorization: Bearer $JORDAN"

# Assigned driver update — 200
curl -sS -X POST "$BASE/v1/shipments/$SHIP/delivery-actions/arrive" \
  -H "Authorization: Bearer $AVERY"

# Queue
curl -sS "$BASE/v1/drivers/me/queue" -H "Authorization: Bearer $AVERY"
```

## Test

```bash
mvn test
```
