package hub.fleettracker.shipment.security;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

/**
 * Local personas aligned with FusionAuth kickstart in services/support.
 * Auth mode bearer-user-id uses the UUID as the Bearer token value.
 */
public final class DemoUsers {

  public static final UUID ADMIN = UUID.fromString("00000000-0000-4000-a000-000000000001");
  public static final UUID DRIVER_AVERY = UUID.fromString("00000000-0000-4000-a000-000000000002");
  public static final UUID DRIVER_JORDAN = UUID.fromString("00000000-0000-4000-a000-000000000003");

  private static final Map<UUID, FleetUser> USERS = Map.of(
      ADMIN, new FleetUser(ADMIN, "admin@bravo.local", List.of(FleetRoles.ADMIN)),
      DRIVER_AVERY, new FleetUser(DRIVER_AVERY, "avery.chen@bravo.local", List.of(FleetRoles.MEMBER)),
      DRIVER_JORDAN, new FleetUser(DRIVER_JORDAN, "jordan.hale@bravo.local", List.of(FleetRoles.MEMBER)),
      UUID.fromString("00000000-0000-4000-a000-000000000004"),
      new FleetUser(
          UUID.fromString("00000000-0000-4000-a000-000000000004"),
          "sam.okonkwo@bravo.local",
          List.of(FleetRoles.VIEWER)),
      UUID.fromString("00000000-0000-4000-a000-000000000005"),
      new FleetUser(
          UUID.fromString("00000000-0000-4000-a000-000000000005"),
          "morgan.ellis@bravo.local",
          List.of(FleetRoles.MEMBER, FleetRoles.VIEWER))
  );

  private DemoUsers() {
  }

  public static Optional<FleetUser> find(UUID id) {
    return Optional.ofNullable(USERS.get(id));
  }
}
