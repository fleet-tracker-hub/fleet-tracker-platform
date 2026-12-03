import { expect, test } from '@playwright/test';
import { assignPl1042 } from '../support/api';
import { bearer, peachLine, personas } from '../support/personas';

test.describe('FL-1 API (platform e2e)', () => {
  test('manager lists available drivers and vehicles', async ({ request }) => {
    const drivers = await request.get('/v1/drivers?available=true', {
      headers: { Authorization: bearer(personas.managerAlex.id) },
    });
    expect(drivers.ok()).toBeTruthy();
    const driverBody = await drivers.json();
    expect(driverBody.items.some((d: { id: string }) => d.id === personas.driverAvery.id)).toBeTruthy();

    const vehicles = await request.get('/v1/vehicles?available=true', {
      headers: { Authorization: bearer(personas.managerAlex.id) },
    });
    expect(vehicles.ok()).toBeTruthy();
    const vehicleBody = await vehicles.json();
    expect(vehicleBody.items.some((v: { id: string }) => v.id === peachLine.vehicleId)).toBeTruthy();
  });

  test('manager assigns PL-1042; Avery can read; Jordan gets 403', async ({ request }) => {
    const assigned = await assignPl1042(request);
    expect(assigned.status).toBe('assigned');
    expect(assigned.assignedDriverId).toBe(personas.driverAvery.id);
    expect(assigned.assignedVehicleId).toBe(peachLine.vehicleId);
    expect(assigned.pickupArea).toBe('Midtown');

    const avery = await request.get(`/v1/shipments/${peachLine.shipmentId}`, {
      headers: { Authorization: bearer(personas.driverAvery.id) },
    });
    expect(avery.ok()).toBeTruthy();

    const jordan = await request.get(`/v1/shipments/${peachLine.shipmentId}`, {
      headers: { Authorization: bearer(personas.driverJordan.id) },
    });
    expect(jordan.status()).toBe(403);
    const problem = await jordan.json();
    expect(problem.reasonCode).toBe('NOT_ASSIGNED_DRIVER');
    expect(problem.callerRoles).toEqual(['driver']);
  });
});
