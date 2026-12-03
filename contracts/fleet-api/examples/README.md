# Fleet API example responses (agreed mocks)

Canonical for **staff-host** Dispatch until OpenAPI is generated from the same shapes. Delivery windows are local Atlanta time (ET) as `HH:mm`.

Stable IDs used across files:

| Entity | Id |
| --- | --- |
| Shipment | `PL-1042` (also `PL-1043` in queue examples) |
| Vehicle | `veh_van_18` |
| Driver (can act) | Avery Chen → FusionAuth-style sub `00000000-0000-4000-a000-000000000002` |
| Driver (same role, cannot act) | Jordan Hale → `00000000-0000-4000-a000-000000000003` |
| Manager (assign) | Alex → `00000000-0000-4000-a000-000000000001` |
| Public tracking token (valid) | `trk_public_allow_9f3c` |
| Public tracking token (revoked) | `trk_public_revoked_1a2b` |

Roles: `manager` (assign), `driver` (own queue / mutate if assigned), optional `viewer` (read-only later).

Clock for stale examples: `observedAt` older than threshold → `stale: true`.
