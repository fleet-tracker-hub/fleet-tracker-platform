# Fleet API endpoints (mock contract)

All authenticated staff routes: `Authorization: Bearer <FusionAuth access_token>` (local demo may use `Bearer <user-uuid>`).  
Problem details use RFC 7807 (`application/problem+json`).

**Hosts:** `staff-host` (Dispatch / Map) uses these FL-1…FL-4 paths. `public-host` (ordering / tracking) uses FL-5 later; it is not an employee OAuth client.

Staff shipment ids are Peach Line display ids (`PL-1042`). Status vocabulary for staff UI: `unassigned` | `assigned` | `en_route`. Assignment body fields: `driverId`, `vehicleId`.

## FL-1 — Dispatch lists, assignment, driver queue

| Method | Path | Caller | Success | Error examples |
| --- | --- | --- | --- | --- |
| `GET` | `/v1/shipments?status=unassigned` | Manager | [`examples/fl1-shipments-unassigned-200.json`](examples/fl1-shipments-unassigned-200.json) | |
| `GET` | `/v1/shipments?status=assigned` | Manager | [`examples/fl1-shipments-assigned-200.json`](examples/fl1-shipments-assigned-200.json) | |
| `GET` | `/v1/drivers?available=true` | Manager | [`examples/fl1-drivers-available-200.json`](examples/fl1-drivers-available-200.json) | |
| `GET` | `/v1/vehicles?available=true` | Manager | [`examples/fl1-vehicles-available-200.json`](examples/fl1-vehicles-available-200.json) | |
| `POST` | `/v1/shipments/{shipmentId}/assignment` | Manager | [`examples/fl1-assign-shipment-200.json`](examples/fl1-assign-shipment-200.json) | |
| `GET` | `/v1/shipments/{shipmentId}` | Manager, or assigned driver | shipment body (same shape as list items) | [`examples/fl1-assign-forbidden-same-role-403.json`](examples/fl1-assign-forbidden-same-role-403.json) |
| `GET` | `/v1/drivers/me/queue` | Driver | [`examples/fl1-driver-queue-200.json`](examples/fl1-driver-queue-200.json) | |
| `POST` | `/v1/shipments/{shipmentId}/delivery-actions/en-route` | Assigned driver only | shipment with `status: en_route` | [`examples/fl1-assign-forbidden-same-role-403.json`](examples/fl1-assign-forbidden-same-role-403.json) |

Two-row auth matrix: [`examples/fl1-assign-authorized-driver-context.json`](examples/fl1-assign-authorized-driver-context.json).

Request body for assign: [`examples/fl1-assign-shipment-request.json`](examples/fl1-assign-shipment-request.json).

## FL-2 — Position snapshot

| Method | Path | Success |
| --- | --- | --- |
| `GET` | `/v1/vehicles/{vehicleId}/position` | [`examples/fl2-vehicle-position-snapshot-200.json`](examples/fl2-vehicle-position-snapshot-200.json) |
| `GET` | `/v1/vehicles/{vehicleId}/position` (stale) | [`examples/fl2-vehicle-position-stale-200.json`](examples/fl2-vehicle-position-stale-200.json) |

Fields: `observedAt`, `feedTime`, `ingestedAt`, `stale`, `staleAfterSeconds`, optional `staleReason`.

## FL-3 — Position stream

| Method | Path | Content-Type | Example |
| --- | --- | --- | --- |
| `GET` | `/v1/vehicles/{vehicleId}/position/stream` | `text/event-stream` | [`examples/fl3-position-stream-sse.txt`](examples/fl3-position-stream-sse.txt) |

Each SSE `data` payload matches the FL-2 snapshot schema (including `stale`).

## FL-4 — Delivery milestones / failures

| Method | Path | Success |
| --- | --- | --- |
| `GET` | `/v1/shipments/{shipmentId}/milestones` | [`examples/fl4-milestones-200.json`](examples/fl4-milestones-200.json) |
| `POST` | `/v1/shipments/{shipmentId}/delivery-actions/fail` | [`examples/fl4-failure-outcome-200.json`](examples/fl4-failure-outcome-200.json) |

Milestone detail beyond `en_route` lives here; FL-1 staff Dispatch only needs the three statuses above.

## FL-5 — Public tracking allowlist

| Method | Path | Success / errors |
| --- | --- | --- |
| `GET` | `/v1/public/tracking/{trackingToken}` | [`examples/fl5-public-tracking-200.json`](examples/fl5-public-tracking-200.json) |
| | | [`examples/fl5-public-tracking-401.json`](examples/fl5-public-tracking-401.json) |
| | | [`examples/fl5-public-tracking-403-revoked.json`](examples/fl5-public-tracking-403-revoked.json) |

Public 200 responses must omit `deniedFields` listed in `allowlist.deniedFields`.
