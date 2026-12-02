package hub.fleettracker.shipment.security;

import java.util.List;
import java.util.UUID;

public record FleetUser(UUID id, String email, List<String> roles) {

  public boolean hasRole(String role) {
    return roles.contains(role);
  }

  public boolean isAdmin() {
    return hasRole(FleetRoles.ADMIN);
  }
}
