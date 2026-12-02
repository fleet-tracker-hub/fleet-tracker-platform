# Fleet API endpoints (mock contract)

All authenticated routes: `Authorization: Bearer <FusionAuth access_token>`.  
Problem details use RFC 7807 (`application/problem+json`).

## FL-1 — Assignment and driver queue

| Method | Path | Caller | Success | Error examples |
| --- | --- | --- | --- | --- |
| `POST` | `/v1/shipments/{shipmentId}/assignment` | Dispatcher / admin | [`examples/fl1-assign-shipment-200.json`](examples/fl1-assign-shipment-200.json) | |
| `GET` | `/v1/drivers/me/queue` | Assigned driver | [`examples/fl1-driver-queue-200.json`](examples/fl1-driver-queue-200.json) | |
| `POST` | `/v1/shipments/{shipmentId}/delivery-actions/arrive` | Assigned driver only | 200 empty or milestone ack | [`examples/fl1-assign-forbidden-same-role-403.json`](examples/fl1-assign-forbidden-same-role-403.json) |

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

## FL-5 — Public tracking allowlist

| Method | Path | Success / errors |
| --- | --- | --- |
| `GET` | `/v1/public/tracking/{trackingToken}` | [`examples/fl5-public-tracking-200.json`](examples/fl5-public-tracking-200.json) |
| | | [`examples/fl5-public-tracking-401.json`](examples/fl5-public-tracking-401.json) |
| | | [`examples/fl5-public-tracking-403-revoked.json`](examples/fl5-public-tracking-403-revoked.json) |

Public 200 responses must omit `deniedFields` listed in `allowlist.deniedFields`.
