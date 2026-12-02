# Fleet API example responses (agreed mocks)

Stable IDs used across files:

| Entity | Id |
| --- | --- |
| Shipment | `shp_01JDEMO000000000000000001` |
| Vehicle | `veh_01JDEMO000000000000000001` |
| Driver (can act) | `usr_driver_avery` → FusionAuth-style sub `00000000-0000-4000-a000-000000000002` |
| Driver (same role, cannot act) | `usr_driver_jordan` → `00000000-0000-4000-a000-000000000003` |
| Public tracking token (valid) | `trk_public_allow_9f3c` |
| Public tracking token (revoked) | `trk_public_revoked_1a2b` |

Clock for stale examples: `observedAt` older than threshold → `stale: true`.
