# Fleet Tracker Platform

This is where local development starts. One Docker Compose project (`fleet-tracker`) runs auth (FusionAuth + Postgres), the Spring API, and the staff web app, and this repo pulls the sibling repos it needs.

All credentials in this README are local demo values for your machine only.

## Developer quickstart

**Prereqs:** Docker Desktop. Node 22+ is only needed if you run web outside Docker, and Java 25 only if you run the backend outside Docker.

1. Clone this repo, then pull the sibling repos and start everything:

   ```bash
   ./bin/up.sh --update
   ```

2. Open:
   - Staff app: http://localhost:5200 (sign in as Alex: `admin@bravo.local` / `Bravo-Admin-1!`)
   - API: http://localhost:18080
   - FusionAuth admin: http://localhost:9011/admin (same Alex login)

3. Stop everything with `./bin/down.sh`. To wipe auth and reseed the personas, run `./services/support/bin/reset.sh -y`.

### Frontend devs: hot reload

To edit web with Vite hot reload instead of the `web-staff` container:

```bash
./bin/up.sh --only support
./bin/up.sh --only backend
cd source/web && npm install && npm run dev:staff   # or your own web checkout
```

Then open http://localhost:5200. Use `localhost`, not `127.0.0.1`, or sign-in redirects and CORS won't match.

## Repo map

| Repo | What it is | Local path |
| --- | --- | --- |
| this repo | Compose, FusionAuth Kickstart, E2E tests, scripts | `.` |
| [`fleet-tracker-web`](https://github.com/fleet-tracker-hub/fleet-tracker-web) | staff-host + remotes (React, Nx, Module Federation) | `source/web` |
| [`fleet-tracker-backend`](https://github.com/fleet-tracker-hub/fleet-tracker-backend) | Spring Boot 4.2 API, Java 25 | `source/backend` |
| [`fleet-tracker-api-spec`](https://github.com/fleet-tracker-hub/fleet-tracker-api-spec) | Canonical staff API contract (OpenAPI + examples) | `source/api-spec` |

Docs in this repo:

- New to FusionAuth or OAuth? Start with [`docs/fusionauth-oauth-primer.md`](docs/fusionauth-oauth-primer.md).
- Why the API looks the way it does: [`docs/api-style-decision.md`](docs/api-style-decision.md).
- Kickstart (the file that seeds FusionAuth) and a note on what it does: `services/support/fusionauth`.
- Playwright E2E tests live here in [`e2e/`](e2e/), not in web. Run them with `./bin/e2e.sh`.

FusionAuth runs version 1.71.1 on PostgreSQL. User search uses the database, so OpenSearch is not part of this stack.

## Sibling sources

The sibling repos clone into `source/<name>`, which is gitignored. The list lives in `bin/sources.conf`.

```bash
./bin/update-source.sh              # clone or update all registered sources
./bin/update-source.sh web          # source/web
./bin/update-source.sh backend      # source/backend
./bin/update-source.sh api-spec     # source/api-spec
```

To register a new repo, add a line to `bin/sources.conf` as `name|git-url|branch`.

## Start and stop

All containers run under the Compose project `fleet-tracker`, defined in the root [`docker-compose.yml`](docker-compose.yml):

| Container | Profile | Role | URL |
| --- | --- | --- | --- |
| `support-db` | support | Postgres for FusionAuth | |
| `support-fusionauth` | support | Auth | http://localhost:9011/admin |
| `be-api` | backend | Spring API | http://localhost:18080 |
| `web-staff` | web | staff-host + remotes | http://localhost:5200 |

```bash
./bin/up.sh --update          # clone/pull sources, start all profiles
./bin/up.sh --only support    # just support-*
./bin/up.sh --only backend    # just be-api
./bin/up.sh --only web        # just web-staff
./bin/down.sh                 # stop all
./bin/down.sh --keep-support  # stop all but leave support-* up
```

Raw Compose, if you need it: `./bin/compose.sh --profile support --profile backend --profile web up -d`

Don't run `docker compose` from inside `services/support` or the backend repo. The old per-folder Compose projects (`fleet-tracker-platform`, `fleet-tracker-backend`) are deprecated; use the scripts above.

### Auth data and Kickstart

Kickstart only runs on an empty FusionAuth database, so changes to `kickstart.json` need a reset.

| Script | Volumes | Kickstart / users |
| --- | --- | --- |
| `services/support/bin/up.sh` | Created if missing; existing data left alone | Runs only on a brand-new empty DB |
| `services/support/bin/down.sh` | Kept (`db_data`, `fusionauth_config`) | Seeded personas stay |
| `services/support/bin/reset.sh` | Removed (`docker compose down -v`), then the stack comes back up | Runs again and recreates Bravo + personas |

`reset.sh` asks for confirmation unless you pass `-y`. To check that Kickstart finished, look for its summary in `./bin/compose.sh logs support-fusionauth`.

## Application

| | |
| --- | --- |
| Name | Bravo |
| Application id | `8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90` |
| Client secret | `bravo-local-client-secret` |
| API key | `bravo-local-dev-api-key` |
| Issuer | `http://localhost:9011` |
| Roles | `manager`, `driver`, `viewer` (default) |
| Redirect URIs | `http://localhost:5200/`, `http://localhost:3000/oauth-redirect` |

Authorization code, refresh token, and password grants are enabled. PKCE is required for the authorization code flow, and clients using PKCE (like staff-host) don't send the client secret. The password and refresh grants below still use the secret.

The login pages use the "Bravo Staff" Simple Theme so they match staff-host's Mantine look.

## Personas

| Persona | Email | Password | Roles |
| --- | --- | --- | --- |
| Alex Manager | `admin@bravo.local` | `Bravo-Admin-1!` | manager (also FusionAuth admin) |
| Avery Chen | `avery.chen@bravo.local` | `Bravo-Avery-1!` | driver |
| Jordan Hale | `jordan.hale@bravo.local` | `Bravo-Jordan-1!` | driver |
| Sam Okonkwo | `sam.okonkwo@bravo.local` | `Bravo-Sam-1!` | viewer |
| Morgan Ellis | `morgan.ellis@bravo.local` | `Bravo-Morgan-1!` | viewer |

After changing Kickstart roles, run `./services/support/bin/reset.sh -y` so FusionAuth reseeds.

## Getting tokens from the command line

The staff app handles sign-in for you. These are for testing the API by hand.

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
