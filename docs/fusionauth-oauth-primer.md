# FusionAuth & OAuth — local primer

Read this against the stack in `services/support`. Everything below maps to what Kickstart already seeded.

## 1. What problem auth solves

Fleet Tracker will have several frontends (map, tracking, dispatcher) and APIs. You need a single answer to:

1. Who is this person?
2. Which app are they using?
3. What are they allowed to do?
4. Can they prove it again later without retyping a password every minute?

**FusionAuth** is the service that answers those questions. It stores users, applications, roles, and issues **tokens** your services trust.

You already run it at `http://localhost:9011`.

## 2. The four OAuth roles (memorize these)

OAuth is a protocol for *delegated access*: an app gets limited permission to act for a user, without the app permanently holding the user’s password (in the production-shaped flows).

| Role | Plain English | In this repo |
| --- | --- | --- |
| **Resource owner** | The human | Jordan, Avery, Sam, … |
| **Client** | The app asking for access | Bravo (`8f3c1a20-…`) — later, each MFE/API client |
| **Authorization server** | Issues tokens after login | FusionAuth |
| **Resource server** | API that accepts tokens | Future shipment / position APIs |

```text
  User (resource owner)
        │
        │  logs in / consents
        ▼
  FusionAuth (authorization server)
        │
        │  access_token (+ optional refresh_token)
        ▼
  Bravo app / MFE (client)  ──Bearer token──▶  your APIs (resource servers)
```

## 3. FusionAuth vocabulary you’ll see in Kickstart

| Term | Meaning |
| --- | --- |
| **Tenant** | Isolation boundary (one default tenant locally). Issuer is `http://localhost:9011`. |
| **Application** | An OAuth client config: redirects, grants, roles. Ours is named **Bravo**. |
| **Client id** | Public id of the application (= application id here). |
| **Client secret** | Password for the *app*, not the user. Proves the server-side client is Bravo. |
| **Registration** | “This user is allowed to use this application,” optionally with **roles**. |
| **API key** | Machine credential for FusionAuth’s *management* APIs (`/api/...`). Not an OAuth user token. |
| **Kickstart** | First-boot script that creates the above so you skip the admin wizard. |

Roles on Bravo today: `manager`, `driver`, `viewer`. They show up inside the JWT as `roles`.

## 4. Tokens: access vs refresh vs id

After a successful OAuth token request you typically get:

| Token | Lifetime (local) | Purpose |
| --- | --- | --- |
| **access_token** | ~1 hour (`timeToLiveInSeconds: 3600`) | Send as `Authorization: Bearer …` to APIs. Short-lived JWT. |
| **refresh_token** | ~30 days | Trade for a new access token without the password. Requires `offline_access` (or equivalent) and refresh grant enabled. |
| **id_token** | Short | OpenID Connect identity claims for the *user* (more relevant in browser login / OIDC). Password grant responses often omit it. |

Decode a JWT (middle segment, base64) and look for:

- `iss` — issuer (`http://localhost:9011`)
- `aud` — audience (Bravo client id)
- `sub` — user id
- `roles` — application roles
- `exp` — expiry

Never put the **client secret** or **API key** in a browser MFE. Those stay on a backend or local curl.

## 5. Grants enabled on Bravo

Kickstart enabled three grants. Learn them in this order.

### A. Password grant (what your curls use today)

Best for **local scripts and learning**. The client sends the user’s username + password directly to `/oauth2/token`.

```text
Client ──POST /oauth2/token
         grant_type=password
         client_id + client_secret
         username + password
         scope=offline_access
      ▶ FusionAuth
      ◀ access_token, refresh_token, userId
```

**Why it’s fine locally:** you’re on your machine with seeded users.  
**Why it’s not the long-term browser shape:** a public SPA should not collect passwords for your auth server if you can use a redirect login instead; password grant is also restricted/removed in many production OAuth profiles.

Try:

```bash
curl -sS -X POST http://localhost:9011/oauth2/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=password" \
  -d "client_id=8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90" \
  -d "client_secret=bravo-local-client-secret" \
  -d "username=jordan.hale@bravo.local" \
  -d "password=Bravo-Jordan-1!" \
  -d "scope=offline_access" | jq .
```

Compare Jordan (`driver`) vs Sam (`viewer`) by decoding `roles` in the JWT.

### B. Refresh token grant

When the access token expires, exchange the refresh token:

```bash
curl -sS -X POST http://localhost:9011/oauth2/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -d "grant_type=refresh_token" \
  -d "client_id=8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90" \
  -d "client_secret=bravo-local-client-secret" \
  -d "refresh_token=PASTE_REFRESH_TOKEN"
```

Mental model: **password (or browser login) is rare; refresh is frequent.**

### C. Authorization code grant (the browser / MFE shape)

This is the flow you’ll want for the dispatcher console and other operator UIs:

```text
1. Browser → FusionAuth /oauth2/authorize  (user logs in on FusionAuth’s pages)
2. FusionAuth → redirects to your app with ?code=...
3. Your backend (or confidential client) → POST /oauth2/token
      grant_type=authorization_code
      code + redirect_uri + client_id + client_secret
4. FusionAuth → access_token (+ refresh_token)
```

Redirect URIs already allowlisted: `http://localhost:3000/oauth-redirect`.

**PKCE** (Proof Key for Code Exchange) is set to `NotRequired` locally. For a public SPA you’d normally require PKCE so a stolen `code` is harder to redeem.

## 6. Two different “login” APIs (don’t confuse them)

| Endpoint | Auth to call it | Returns | Use when |
| --- | --- | --- | --- |
| `POST /oauth2/token` | client id + secret | OAuth tokens | Standards-based app login |
| `POST /api/login` | FusionAuth **API key** | User JSON + token | Server-side / admin-style login against FusionAuth’s API |

`/api/login` is convenient for demos. Product MFEs should prefer OAuth (`/oauth2/...`) so you’re speaking the same protocol every library expects.

## 7. How this plugs into Fleet Tracker

```text
                  ┌─────────────┐
                  │ FusionAuth  │
                  │  users/roles│
                  └──────┬──────┘
                         │ JWT (roles: manager|driver|viewer)
        ┌────────────────┼────────────────┐
        ▼                ▼                ▼
   Map MFE         Tracking MFE     Dispatcher MFE
   (read pos)      (read ship)      (assign / exception)
        │                │                │
        └────────────────┼────────────────┘
                         ▼
              fleet-tracker-backend checks Bearer
              (today: user-id demo; next: JWT)
```

Role mapping (one Bravo staff client; public-host is not employee login):

- **viewer** — read-only staff
- **driver** — own queue / mutate if assigned to the shipment
- **manager** — Dispatch: assign driver + vehicle

### FL-1 bridge (`fleet-tracker-backend` → `source/backend`)

Backend repo: [fleet-tracker-hub/fleet-tracker-backend](https://github.com/fleet-tracker-hub/fleet-tracker-backend) (Java 25, Spring Boot 4.2).  
Contract: [fleet-tracker-api-spec](https://github.com/fleet-tracker-hub/fleet-tracker-api-spec) → `source/api-spec`.

The Spring API for shipment assignment uses the **same persona UUIDs** as Kickstart, but auth is temporarily:

```http
Authorization: Bearer <user-uuid>
```

not a FusionAuth JWT yet. That keeps curl demos simple while FL-1 authorization rules are proven.

| Persona | User id (Bearer value) | FL-1 use |
| --- | --- | --- |
| Alex Manager | `00000000-0000-4000-a000-000000000001` | `manager` — assigns driver + vehicle |
| Avery Chen | `00000000-0000-4000-a000-000000000002` | `driver` — assigned — can GET/update |
| Jordan Hale | `00000000-0000-4000-a000-000000000003` | Same `driver` role — **403** if not assigned |

```bash
./bin/update-source.sh backend
cd source/backend
./bin/run.sh
./bin/demo-fl1.sh
```

**Important:** FusionAuth access tokens are JWTs. Sending a FusionAuth `access_token` to the API today will **not** authenticate (the filter expects a raw UUID). Next step after this primer: validate JWTs (`iss`, `aud`, `exp`, signature via JWKS) and map `sub` → the same authorization checks.

## 8. Hands-on lab (30–45 minutes)

Do these in order. Stack: `cd services/support && docker compose up -d`.

1. **Health** — `curl -s -o /dev/null -w "%{http_code}\n" http://localhost:9011/api/status` → `200`.
2. **Password grant** as Jordan; save `access_token` and `refresh_token`.
3. **Decode** the access token (jwt.io or `jq` + base64). Confirm `iss`, `aud`, `sub`, `roles`.
4. **userinfo** — `curl -s http://localhost:9011/oauth2/userinfo -H "Authorization: Bearer $ACCESS" | jq .`
5. **Refresh** — get a new access token; note the old one still works until `exp`.
6. **Negative test** — wrong password → `invalid_grant`.
7. **Role contrast** — login as Sam; confirm `roles: ["viewer"]`.
8. **Admin UI** — open http://localhost:9011/admin as `admin@bravo.local` / `Bravo-Admin-1!`. Find Applications → Bravo → OAuth and match Kickstart fields.
9. **Optional** — start an authorization-code login in the browser:  
   `http://localhost:9011/oauth2/authorize?client_id=8f3c1a20-6b4e-4d11-9c7a-2e5b0f1d6a90&response_type=code&redirect_uri=http://localhost:3000/oauth-redirect&scope=openid%20offline_access`  
   (You’ll land on a redirect URL that 404s unless something listens on `:3000` — that’s OK; grab `code` from the address bar and redeem it with curl.)

## 9. Common gotchas

- **Kickstart only runs on an empty DB.** Changing `kickstart.json` needs `docker compose down -v` then `up -d`.
- **User must be registered** to Bravo (`requireRegistration: true`). Kickstart already did that for the personas.
- **API key ≠ access token.** Don’t send `bravo-local-dev-api-key` as a Bearer token to your future APIs.
- **Client secret in frontend** = anyone can impersonate your confidential client. For browser apps, plan a BFF (backend-for-frontend) or public client + PKCE later.
- **Password grant** is a learning tool here, not the end-state for customer-facing login.

## 10. Short glossary

- **OAuth 2.0** — authorization framework (access to APIs).
- **OpenID Connect (OIDC)** — identity layer on top of OAuth (`openid` scope, id_token, userinfo).
- **JWT** — signed JSON token format FusionAuth uses for access tokens here.
- **Scope** — coarse permissions requested at token time (`openid`, `offline_access`, …).
- **Role** — application-specific authorization FusionAuth embeds for Bravo.

## Further reading (official)

- [OAuth 2.0 overview (FusionAuth)](https://fusionauth.io/docs/lifecycle/authenticate-users/oauth/)
- [Authorization code grant](https://fusionauth.io/docs/lifecycle/authenticate-users/oauth/endpoints)
- [Kickstart](https://fusionauth.io/docs/get-started/develop/kickstart)

When this clicks, next digest topic is: **validate FusionAuth JWTs in `fleet-tracker-backend`** (signature, `iss`, `aud`, `exp`, then keep the FL-1 assignment checks on `sub` / roles). See [fleet-tracker-backend](https://github.com/fleet-tracker-hub/fleet-tracker-backend).
