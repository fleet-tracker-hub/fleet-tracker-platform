package hub.fleettracker.shipment.domain;

import java.util.Objects;

public final class Shipment {

  private final String id;
  private final String customerName;
  private final String stopLabel;
  private ShipmentStatus status;
  private Assignment assignment;

  public Shipment(String id, String customerName, String stopLabel, ShipmentStatus status) {
    this.id = Objects.requireNonNull(id);
    this.customerName = Objects.requireNonNull(customerName);
    this.stopLabel = Objects.requireNonNull(stopLabel);
    this.status = Objects.requireNonNull(status);
  }

  public String id() {
    return id;
  }

  public String customerName() {
    return customerName;
  }

  public String stopLabel() {
    return stopLabel;
  }

  public ShipmentStatus status() {
    return status;
  }

  public Assignment assignment() {
    return assignment;
  }

  public void assign(Assignment assignment) {
    this.assignment = Objects.requireNonNull(assignment);
    this.status = ShipmentStatus.assigned;
  }

  public void markArrived() {
    this.status = ShipmentStatus.arrived;
  }

  public boolean isAssignedTo(java.util.UUID driverUserId) {
    return assignment != null && assignment.driverUserId().equals(driverUserId);
  }
}
