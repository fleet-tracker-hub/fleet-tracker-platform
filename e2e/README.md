# Platform E2E (Playwright)

Playwright lives here so **`source/web` stays lean**. Specs talk to:

| Project | Target | Env |
| --- | --- | --- |
| **api** | `fleet-tracker-backend` | `API_BASE_URL` (default `http://127.0.0.1:18080`) |
| **staff-ui** | staff-host | `STAFF_HOST_URL` (default `http://127.0.0.1:5200`) |

Auth in these tests is still **demo Bearer UUID** (same personas as FusionAuth Kickstart), **not** a FusionAuth JWT.

## Run

From platform root (preferred):

```bash
./bin/e2e.sh              # ensure be-api, then Playwright (api + staff-ui; UI may skip)
./bin/e2e.sh --ui         # require staff-host; fail UI tests if missing / not wired
./bin/e2e.sh --api-only   # skip staff-ui project
```

Or locally in this folder after `npm install`:

```bash
npx playwright install chromium
npm run test:api
npm run test:ui
npm run report
```

Reports: `e2e/playwright-report/` (gitignored).

---

## Coverage by use case

### FL-1 — List available drivers (manager)

| | Scenario |
| --- | --- |
| **Covered** | `GET /v1/drivers?available=true` as Alex Manager returns Avery Chen |
| **Not covered** | Empty fleet / no available drivers; viewer or driver calling the list; pagination / filters beyond `available=true` |

Spec: `tests/api/fl1-assign-shipment.spec.ts`

### FL-1 — List available vehicles (manager)

| | Scenario |
| --- | --- |
| **Covered** | `GET /v1/vehicles?available=true` as Alex Manager returns Van 18 (`veh_van_18`) |
| **Not covered** | Empty fleet; non-manager callers; other vehicle filters |

Spec: `tests/api/fl1-assign-shipment.spec.ts`

### FL-1 — Assign shipment PL-1042 (manager → Avery + Van 18)

| | Scenario |
| --- | --- |
| **Covered (API)** | `POST /v1/shipments/PL-1042/assignment` as manager; response `status=assigned`, driver/vehicle ids, `pickupArea=Midtown` |
| **Covered (UI, optional)** | Dispatch: Unassigned tab → select PL-1042 → choose Avery + Van 18 → Assign → row on Assigned tab (skips unless staff-host is up and Dispatch UI is wired; use `--ui` / `E2E_UI=1` to fail instead of skip) |
| **Not covered** | Re-assign / conflict (409); assign without driver or vehicle; manager vs viewer role denial on assign; notes validation; concurrent assigns |

Specs: `tests/api/fl1-assign-shipment.spec.ts`, `tests/staff/fl1-assign-shipment.spec.ts`

### FL-1 — Assigned driver can read shipment

| | Scenario |
| --- | --- |
| **Covered** | After assign, Avery `GET /v1/shipments/PL-1042` succeeds |
| **Not covered** | Driver update / status mutate after assign; driver’s own queue list; map / tracking MFEs |

Spec: `tests/api/fl1-assign-shipment.spec.ts`

### FL-1 — Unassigned driver denied

| | Scenario |
| --- | --- |
| **Covered** | Jordan `GET /v1/shipments/PL-1042` → **403**, `reasonCode=NOT_ASSIGNED_DRIVER`, `callerRoles=['driver']` |
| **Not covered** | Same denial on mutate endpoints; anonymous / missing Bearer; wrong UUID format |

Spec: `tests/api/fl1-assign-shipment.spec.ts`

### Staff auth / FusionAuth

| | Scenario |
| --- | --- |
| **Covered** | N/A in Playwright today — API uses `Authorization: Bearer <persona-uuid>`; UI sets `localStorage` `fleet.demoUserId` |
| **Not covered** | FusionAuth login UI / OIDC / PKCE; access-token JWT to backend; Kickstart password grant; CORS browser path as a dedicated assertion; Docker Compose health |

### Later features (FL-2 … FL-5)

| | Scenario |
| --- | --- |
| **Covered** | None |
| **Not covered** | Exceptions, live map, public ordering / tracking, multi-tenant, production auth |

---

## Personas (keep in sync)

Defined in `tests/support/personas.ts` — same UUIDs as Kickstart + backend demo users:

| Persona | Role | FL-1 use in e2e |
| --- | --- | --- |
| Alex Manager | manager | lists + assigns |
| Avery Chen | driver | assigned reader |
| Jordan Hale | driver | 403 when not assigned |
| Peach Line PL-1042 / Van 18 | — | shipment + vehicle under test |
