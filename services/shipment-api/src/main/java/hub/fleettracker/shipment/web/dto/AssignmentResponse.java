package hub.fleettracker.shipment.web.dto;

import java.time.Instant;
import java.util.UUID;

public record AssignmentResponse(
    String vehicleId,
    UUID driverUserId,
    Instant assignedAt,
    UUID assignedByUserId
) {
}
