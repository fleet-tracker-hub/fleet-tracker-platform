package hub.fleettracker.shipment.service;

public final class ShipmentNotFoundException extends RuntimeException {

  private final String shipmentId;

  public ShipmentNotFoundException(String shipmentId) {
    super("Shipment " + shipmentId + " was not found");
    this.shipmentId = shipmentId;
  }

  public String getShipmentId() {
    return shipmentId;
  }
}
