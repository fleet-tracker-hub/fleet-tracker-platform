import { expect, test } from '@playwright/test';
import { dispatchPage } from '../support/pages/dispatch';
import { peachLine, personas } from '../support/personas';

/**
 * UI journey against staff-host. Skips until Dispatch is up and exposes Unassigned / Assign.
 * Set E2E_UI=1 to fail instead of skip when the UI is not ready.
 */
test.describe('FL-1 staff-host Dispatch', () => {
  test('manager assigns unassigned shipment PL-1042', async ({ page, request }) => {
    const probe = await request.get('/').catch(() => null);
    if (!probe || !probe.ok()) {
      test.skip(
        process.env.E2E_UI !== '1',
        'staff-host not reachable — start it or run API project only (./bin/e2e.sh --api-only)',
      );
    }

    await page.goto('/');
    const unassignedTab = page.getByRole('tab', { name: /unassigned/i });
    const ready = await unassignedTab.isVisible().catch(() => false);

    if (!ready) {
      test.skip(
        process.env.E2E_UI !== '1',
        'staff-host Dispatch UI not wired yet — API coverage lives in tests/api',
      );
    }

    await page.evaluate((managerId) => {
      localStorage.setItem('fleet.demoUserId', managerId);
    }, personas.managerAlex.id);

    await dispatchPage.openUnassigned(page);
    await dispatchPage.selectShipment(page, peachLine.shipmentId);
    await dispatchPage.chooseDriver(page, personas.driverAvery.name);
    await dispatchPage.chooseVehicle(page, peachLine.vehicleName);
    await dispatchPage.submitAssign(page);
    await dispatchPage.expectAssignedTabShows(page, peachLine.shipmentId);
    await expect(page.getByText(personas.driverAvery.name)).toBeVisible();
  });
});
