# API style decision (FL-1 … FL-5)

## Recommendation

**Use REST + OpenAPI as the shared contract.** Do **not** start with GraphQL. Do **not** add an API gateway yet.

| Option | Verdict for this split |
| --- | --- |
| **REST (OpenAPI)** | **Chosen.** Easy mocks, clear resources, Spring Boot native, Brian can stub by path. |
| **GraphQL** | Defer. Flexible queries help later; slows agreeing on fixed example payloads and complicates auth error shapes for FL-5. |
| **API gateway / BFF** | Defer. One Spring API behind HTTPS is enough until web + driver need aggregation or different auth edges. |

**Streaming:** vehicle positions use **SSE** (`text/event-stream`) for FL-3. Snapshot remains plain `GET` JSON (FL-2).

**Auth:** Bearer JWT from FusionAuth. Public tracking uses a short-lived **tracking token** in the path or query (allowlisted), not the driver JWT.

Base URL (local mock / real API):

```text
https://api.fleet-tracker.local/v1
```

Canonical OpenAPI + fixtures: [`fleet-tracker-api-spec`](https://github.com/fleet-tracker-hub/fleet-tracker-api-spec) (clone → `source/api-spec`). Brian’s web app should treat those JSON bodies / `openapi.yaml` as canonical until clients generate from the same shapes.

**staff-host** (Dispatch / Map) consumes the FL-1…FL-4 staff contract (Peach Line shapes, `manager` / `driver` roles, one Bravo OAuth client). **public-host** (ordering / tracking) uses FL-5 later and is not an employee login client.
