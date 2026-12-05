import { expect, Page } from '@playwright/test';
import { peachLine } from '../personas';

/**
 * Page object for staff-host Dispatch.
 * Prefer roles / test ids over CSS. Align selectors with Brian as UI lands.
 */
export const dispatchPage = {
  async openUnassigned(page: Page) {
    await page.goto('/');
    await page.getByRole('tab', { name: /unassigned/i }).click();
  },

  async selectShipment(page: Page, shipmentId = peachLine.shipmentId) {
    await page.getByRole('row', { name: new RegExp(shipmentId) }).click();
  },

  async chooseDriver(page: Page, driverName: string) {
    await page.getByLabel(/driver/i).selectOption({ label: driverName });
  },

  async chooseVehicle(page: Page, vehicleName: string) {
    await page.getByLabel(/vehicle/i).selectOption({ label: vehicleName });
  },

  async submitAssign(page: Page) {
    await page.getByRole('button', { name: /assign/i }).click();
  },

  async expectAssignedTabShows(page: Page, shipmentId = peachLine.shipmentId) {
    await page.getByRole('tab', { name: /assigned/i }).click();
    await expect(page.getByRole('row', { name: new RegExp(shipmentId) })).toBeVisible();
  },
};
