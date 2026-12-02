package hub.fleettracker.shipment.service;

import java.util.List;
import java.util.UUID;

public final class AssignmentNotPermittedException extends RuntimeException {

  private final String shipmentId;
  private final UUID callerUserId;
  private final List<String> callerRoles;
  private final UUID assignedDriverUserId;
  private final String reasonCode;

  public AssignmentNotPermittedException(
      String shipmentId,
      UUID callerUserId,
      List<String> callerRoles,
      UUID assignedDriverUserId,
      String reasonCode,
      String detail
  ) {
    super(detail);
    this.shipmentId = shipmentId;
    this.callerUserId = callerUserId;
    this.callerRoles = List.copyOf(callerRoles);
    this.assignedDriverUserId = assignedDriverUserId;
    this.reasonCode = reasonCode;
  }

  public String getShipmentId() {
    return shipmentId;
  }

  public UUID getCallerUserId() {
    return callerUserId;
  }

  public List<String> getCallerRoles() {
    return callerRoles;
  }

  public UUID getAssignedDriverUserId() {
    return assignedDriverUserId;
  }

  public String getReasonCode() {
    return reasonCode;
  }
}
