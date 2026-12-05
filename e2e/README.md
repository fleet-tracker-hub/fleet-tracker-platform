# Platform E2E (Playwright)

Playwright lives here so **`source/web` stays lean**. Specs talk to:

- **api** project → `fleet-tracker-backend` (`API_BASE_URL`, default `http://127.0.0.1:18080`)
- **staff-ui** project → staff-host (`STAFF_HOST_URL`, default `http://127.0.0.1:5200`)

## Run

From platform root (preferred):

```bash
./bin/e2e.sh              # backend + Playwright (API project)
./bin/e2e.sh --ui         # also require staff-host; fail UI tests if missing
./bin/e2e.sh --api-only   # skip UI project
```

Or locally in this folder after `npm install`:

```bash
npx playwright install chromium
npm run test:api
npm run test:ui
npm run report
```

Reports: `e2e/playwright-report/` (gitignored).
