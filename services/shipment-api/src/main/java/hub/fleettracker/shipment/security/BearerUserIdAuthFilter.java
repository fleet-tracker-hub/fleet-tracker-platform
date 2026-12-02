package hub.fleettracker.shipment.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.UUID;
import org.springframework.http.HttpHeaders;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * Demo auth: {@code Authorization: Bearer <user-uuid>}.
 * Replace later with FusionAuth JWT validation without changing controllers.
 */
public final class BearerUserIdAuthFilter extends OncePerRequestFilter {

  @Override
  protected void doFilterInternal(
      HttpServletRequest request,
      HttpServletResponse response,
      FilterChain filterChain
  ) throws ServletException, IOException {
    String header = request.getHeader(HttpHeaders.AUTHORIZATION);
    if (header != null && header.regionMatches(true, 0, "Bearer ", 0, 7)) {
      String token = header.substring(7).trim();
      try {
        UUID userId = UUID.fromString(token);
        DemoUsers.find(userId).ifPresent(user ->
            SecurityContextHolder.getContext().setAuthentication(new FleetAuthentication(user)));
      } catch (IllegalArgumentException ignored) {
        // Leave unauthenticated; entry point returns 401.
      }
    }
    filterChain.doFilter(request, response);
  }
}
