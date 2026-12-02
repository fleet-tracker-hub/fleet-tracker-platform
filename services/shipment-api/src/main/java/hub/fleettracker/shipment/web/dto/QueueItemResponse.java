package hub.fleettracker.shipment.web.dto;

public record QueueItemResponse(
    String shipmentId,
    int sequence,
    String status,
    String customerName,
    String stopLabel,
    String vehicleId
) {
}
