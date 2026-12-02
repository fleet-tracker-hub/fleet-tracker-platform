package hub.fleettracker.shipment.web;

import java.util.List;
import java.util.UUID;

public record ProblemDetails(
    String type,
    String title,
    int status,
    String detail,
    String instance,
    String shipmentId,
    UUID callerUserId,
    List<String> callerRoles,
    UUID assignedDriverUserId,
    String reasonCode
) {
}
