package hub.fleettracker.shipment.security;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

public final class SecuritySupport {

  private SecuritySupport() {
  }

  public static FleetUser currentUser() {
    Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
    if (authentication instanceof FleetAuthentication fleetAuthentication) {
      return fleetAuthentication.getPrincipal();
    }
    throw new AccessDeniedException("Not authenticated as a fleet user");
  }
}
