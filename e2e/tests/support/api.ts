import { APIRequestContext, expect } from '@playwright/test';
import { bearer, peachLine, personas } from './personas';

export async function assignPl1042(request: APIRequestContext) {
  const res = await request.post(`/v1/shipments/${peachLine.shipmentId}/assignment`, {
    headers: {
      Authorization: bearer(personas.managerAlex.id),
      'Content-Type': 'application/json',
    },
    data: {
      driverId: personas.driverAvery.id,
      vehicleId: peachLine.vehicleId,
      notes: 'E2E assign',
    },
  });
  expect(res.ok(), await res.text()).toBeTruthy();
  return res.json();
}
