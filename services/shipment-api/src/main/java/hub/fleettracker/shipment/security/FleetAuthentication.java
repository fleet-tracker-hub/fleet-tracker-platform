package hub.fleettracker.shipment.security;

import java.util.Collection;
import java.util.stream.Collectors;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;

public final class FleetAuthentication extends AbstractAuthenticationToken {

  private final FleetUser principal;

  public FleetAuthentication(FleetUser principal) {
    super(toAuthorities(principal));
    this.principal = principal;
    setAuthenticated(true);
  }

  private static Collection<? extends GrantedAuthority> toAuthorities(FleetUser user) {
    return user.roles().stream()
        .map(role -> new SimpleGrantedAuthority("ROLE_" + role))
        .collect(Collectors.toUnmodifiableSet());
  }

  @Override
  public Object getCredentials() {
    return "";
  }

  @Override
  public FleetUser getPrincipal() {
    return principal;
  }
}
