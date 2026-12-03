# Fleet Tracker Platform

Local platform repo. Authentication for support lives in `services/support` and runs FusionAuth 1.71.1 with PostgreSQL. User search uses the database, so OpenSearch is not part of this stack. Kickstart and a short note on what it does are under `services/support/fusionauth`.

These credentials are for this machine only.

Learning FusionAuth and OAuth first? Read [`docs/fusionauth-oauth-primer.md`](docs/fusionauth-oauth-primer.md).

API style + agreed FL-1…FL-5 mock responses (Brian web / William API): [`docs/api-style-decision.md`](docs/api-style-decision.md) and [`contracts/fleet-api/`](contracts/fleet-api/). **`contracts/fleet-api` is canonical for staff-host Dispatch** (Peach Line shapes).

Backend API lives in its own repo: [`fleet-tracker-hub/fleet-tracker-api`](https://github.com/fleet-tracker-hub/fleet-tracker-api) (Java 25, Spring Boot 4.2). Clone it with `./bin/update-source.sh backend` → `source/backend`.

Playwright E2E lives in this platform repo under [`e2e/`](e2e/) (not in web). Run with `./bin/e2e.sh`.

## Sibling sources

Other hub repos clone under `source/<name>` (gitignored). Registry: `bin/sources.conf`.

```bash
./bin/update-source.sh              # clone/update all registered sources
./bin/update-source.sh web          # → source/web
./bin/update-source.sh backend      # → source/backend (fleet-tracker-api)
```

Add more lines to `bin/sources.conf` as `name|git-url|branch` when new repos appear.

## Start

From the repo root (or anywhere):

```bash
./services/support/bin/up.sh      # start + wait until /api/status is 200
./services/support/bin/down.sh    # stop; keep volumes / seeded users
./services/support/bin/reset.sh   # delete volumes, reseed, start again
```

| Script | Volumes | Kickstart / users |
| --- | --- | --- |
| `up.sh` | Creates if missing; leaves existing data alone | Runs only on a brand-new empty DB |
| `down.sh` | Kept (`db_data`, `fusionauth_config`) | Seeded personas stay |
| `reset.sh` | Removed via `docker compose down -v`, then stack comes back up | Kickstart runs again and recreates Bravo + personas |

`reset.sh` asks for confirmation unless you pass `-y`. Use it when you change `kickstart.json` or want a clean auth DB.

Admin UI: http://localhost:9011/admin

You can still use `docker compose` directly from `services/support` if you prefer.

## Application

| | |
| --- | --- |
| Name | Bravo |
| Application id | `8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90` |
| Client secret | `bravo-local-client-secret` |
| API key | `bravo-local-dev-api-key` |
| Issuer | `http://localhost:9011` |

Password, authorization code, and refresh token grants are enabled. PKCE is not required for local clients.

## Personas

| Persona | Email | Password | Roles |
| --- | --- | --- | --- |
| Alex Manager | `admin@bravo.local` | `Bravo-Admin-1!` | manager (also FusionAuth admin) |
| Avery Chen | `avery.chen@bravo.local` | `Bravo-Avery-1!` | driver |
| Jordan Hale | `jordan.hale@bravo.local` | `Bravo-Jordan-1!` | driver |
| Sam Okonkwo | `sam.okonkwo@bravo.local` | `Bravo-Sam-1!` | viewer |
| Morgan Ellis | `morgan.ellis@bravo.local` | `Bravo-Morgan-1!` | manager, viewer |

After changing Kickstart roles, run `./services/support/bin/reset.sh -y` so FusionAuth reseeds.

## Login

Password grant:

```bash
curl -sS -X POST http://localhost:9011/oauth2/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=password" \
  -d "client_id=8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90" \
  -d "client_secret=bravo-local-client-secret" \
  -d "username=jordan.hale@bravo.local" \
  -d "password=Bravo-Jordan-1!" \
  -d "scope=offline_access"
```

The response includes `access_token`, `refresh_token`, and `userId`. Swap the email and password for another persona.

Login API:

```bash
curl -sS -X POST http://localhost:9011/api/login \
  -H "Authorization: bravo-local-dev-api-key" \
  -H "Content-Type: application/json" \
  -d '{"loginId":"avery.chen@bravo.local","password":"Bravo-Avery-1!","applicationId":"8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90"}'
```

Refresh an access token:

```bash
curl -sS -X POST http://localhost:9011/oauth2/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=refresh_token" \
  -d "client_id=8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90" \
  -d "client_secret=bravo-local-client-secret" \
  -d "refresh_token=REFRESH_TOKEN"
```

Read the current user:

```bash
curl -sS http://localhost:9011/oauth2/userinfo \
  -H "Authorization: Bearer ACCESS_TOKEN"
```
