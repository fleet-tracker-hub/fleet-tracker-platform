import { defineConfig, devices } from '@playwright/test';

const staffHostUrl = process.env.STAFF_HOST_URL ?? 'http://127.0.0.1:5200';
const apiBaseUrl = process.env.API_BASE_URL ?? 'http://127.0.0.1:18080';

export default defineConfig({
  testDir: './tests',
  fullyParallel: false,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: [
    ['list'],
    ['html', { open: 'never', outputFolder: 'playwright-report' }],
    ['junit', { outputFile: 'playwright-report/junit.xml' }],
  ],
  use: {
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
  },
  projects: [
    {
      name: 'api',
      testMatch: /api\/.*\.spec\.ts/,
      use: {
        baseURL: apiBaseUrl,
        extraHTTPHeaders: {
          Accept: 'application/json',
        },
      },
    },
    {
      name: 'staff-ui',
      testMatch: /staff\/.*\.spec\.ts/,
      use: {
        ...devices['Desktop Chrome'],
        baseURL: staffHostUrl,
      },
    },
  ],
});
