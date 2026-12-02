package hub.fleettracker.shipment.domain;

import java.time.Instant;
import java.util.UUID;

public record Assignment(
    String vehicleId,
    UUID driverUserId,
    Instant assignedAt,
    UUID assignedByUserId
) {
}
