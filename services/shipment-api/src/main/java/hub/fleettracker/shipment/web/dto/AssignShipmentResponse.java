package hub.fleettracker.shipment.web.dto;

public record AssignShipmentResponse(
    String shipmentId,
    String status,
    AssignmentResponse assignment,
    DriverQueueSnippet queue
) {
  public record DriverQueueSnippet(
      java.util.UUID driverUserId,
      int position,
      java.util.List<QueueItemResponse> items
  ) {
  }
}
