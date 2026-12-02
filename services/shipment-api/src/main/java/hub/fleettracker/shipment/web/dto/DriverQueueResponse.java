package hub.fleettracker.shipment.web.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record DriverQueueResponse(
    UUID driverUserId,
    Instant generatedAt,
    List<QueueItemResponse> items
) {
}
