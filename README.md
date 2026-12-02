# Fleet Tracker Platform

Local platform repo. Authentication for support lives in `services/support` and runs FusionAuth 1.71.1 with PostgreSQL. User search uses the database, so OpenSearch is not part of this stack. Kickstart and a short note on what it does are under `services/support/fusionauth`.

These credentials are for this machine only.

Learning FusionAuth and OAuth first? Read [`docs/fusionauth-oauth-primer.md`](docs/fusionauth-oauth-primer.md).

## Start

From `services/support`:

```bash
docker compose up -d
```

FusionAuth is ready when this returns `200`:

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://localhost:9011/api/status
```

Admin UI: http://localhost:9011/admin

Stop the stack with `docker compose down` from the same directory. Kickstart runs only against an empty database. To reseed users, run `docker compose down -v` and then `docker compose up -d`.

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
| Alex Admin | `admin@bravo.local` | `Bravo-Admin-1!` | admin, and FusionAuth admin |
| Avery Chen | `avery.chen@bravo.local` | `Bravo-Avery-1!` | admin |
| Jordan Hale | `jordan.hale@bravo.local` | `Bravo-Jordan-1!` | member |
| Sam Okonkwo | `sam.okonkwo@bravo.local` | `Bravo-Sam-1!` | viewer |
| Morgan Ellis | `morgan.ellis@bravo.local` | `Bravo-Morgan-1!` | member, viewer |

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
