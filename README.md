# Fleet Tracker Platform

Local platform repo. Authentication for support lives in `services/support` and runs FusionAuth 1.71.1 with PostgreSQL. User search uses the database, so OpenSearch is not part of this stack. Kickstart and a short note on what it does are under `services/support/fusionauth`.

These credentials are for this machine only.

Learning FusionAuth and OAuth first? Read [`docs/fusionauth-oauth-primer.md`](docs/fusionauth-oauth-primer.md).

API style: [`docs/api-style-decision.md`](docs/api-style-decision.md). **Canonical staff contract** (OpenAPI + examples): [`fleet-tracker-api-spec`](https://github.com/fleet-tracker-hub/fleet-tracker-api-spec) → `./bin/update-source.sh api-spec` → `source/api-spec`.

Backend implementation: [`fleet-tracker-backend`](https://github.com/fleet-tracker-hub/fleet-tracker-backend) (Java 25, Spring Boot 4.2). Clone with `./bin/update-source.sh backend` → `source/backend`.

Playwright E2E lives in this platform repo under [`e2e/`](e2e/) (not in web). Run with `./bin/e2e.sh`.

## Sibling sources

Other hub repos clone under `source/<name>` (gitignored). Registry: `bin/sources.conf`.

```bash
./bin/update-source.sh              # clone/update all registered sources
./bin/update-source.sh web          # → source/web
./bin/update-source.sh backend      # → source/backend (fleet-tracker-backend)
./bin/update-source.sh api-spec     # → source/api-spec (OpenAPI + examples)
```

Add more lines to `bin/sources.conf` as `name|git-url|branch` when new repos appear.

## Start

All containers run under Docker Compose project **`fleet-tracker`**:

| Container | Profile | Role |
| --- | --- | --- |
| `support-db` | support | Postgres for FusionAuth |
| `support-fusionauth` | support | Auth |
| `be-api` | backend | Spring API |
| `web-staff` | web | staff-host + remotes |

```bash
./bin/up.sh --update          # clone/pull sources, start all profiles
./bin/up.sh --only support    # just support-*
./bin/up.sh --only backend    # just be-api
./bin/up.sh --only web        # just web-staff
./bin/down.sh                 # stop all
./bin/down.sh --keep-support  # leave support-* up
```

Backend-only / support-only:

```bash
./services/backend/bin/up.sh
./services/support/bin/up.sh
./services/support/bin/reset.sh   # wipe FA volumes + reseed Kickstart
```

Deprecate old per-folder compose projects (`fleet-tracker-platform`, `fleet-tracker-backend`); use root [`docker-compose.yml`](docker-compose.yml) only.

| Script | Volumes | Kickstart / users |
| --- | --- | --- |
| `services/support/bin/up.sh` | Creates if missing; leaves existing data alone | Runs only on a brand-new empty DB |
| `services/support/bin/down.sh` | Kept (`db_data`, `fusionauth_config`) | Seeded personas stay |
| `services/support/bin/reset.sh` | Removed via `docker compose down -v`, then stack comes back up | Kickstart runs again and recreates Bravo + personas |

`reset.sh` asks for confirmation unless you pass `-y`. Use it when you change `kickstart.json` or want a clean auth DB.

After `./bin/up.sh`: FusionAuth http://localhost:9011/admin · be-api http://localhost:18080 · web-staff http://localhost:5200.

Raw Compose: `./bin/compose.sh --profile support --profile backend --profile web up -d`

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
