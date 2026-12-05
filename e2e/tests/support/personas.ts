/** FusionAuth / demo Bearer UUIDs — keep in sync with Kickstart + fleet-tracker-api DemoUsers. */
export const personas = {
  managerAlex: {
    id: '00000000-0000-4000-a000-000000000001',
    email: 'admin@bravo.local',
    role: 'manager',
  },
  driverAvery: {
    id: '00000000-0000-4000-a000-000000000002',
    email: 'avery.chen@bravo.local',
    role: 'driver',
    name: 'Avery Chen',
  },
  driverJordan: {
    id: '00000000-0000-4000-a000-000000000003',
    email: 'jordan.hale@bravo.local',
    role: 'driver',
    name: 'Jordan Hale',
  },
} as const;

export const peachLine = {
  shipmentId: 'PL-1042',
  vehicleId: 'veh_van_18',
  vehicleName: 'Van 18',
} as const;

export function bearer(userId: string): string {
  return `Bearer ${userId}`;
}
