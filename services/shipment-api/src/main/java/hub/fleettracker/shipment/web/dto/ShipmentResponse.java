package hub.fleettracker.shipment.web.dto;

public record ShipmentResponse(
    String shipmentId,
    String status,
    String customerName,
    String stopLabel,
    AssignmentResponse assignment
) {
}
