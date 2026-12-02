package hub.fleettracker.shipment.service;

import hub.fleettracker.shipment.domain.Shipment;
import hub.fleettracker.shipment.domain.ShipmentStatus;
import jakarta.annotation.PostConstruct;
import java.util.Collection;
import java.util.Comparator;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.stereotype.Repository;

@Repository
public class InMemoryShipmentRepository implements ShipmentRepository {

  public static final String SHIPMENT_1 = "shp_01JDEMO000000000000000001";
  public static final String SHIPMENT_2 = "shp_01JDEMO000000000000000002";
  public static final String VEHICLE_1 = "veh_01JDEMO000000000000000001";

  private final Map<String, Shipment> shipments = new ConcurrentHashMap<>();

  @PostConstruct
  void seed() {
    save(new Shipment(SHIPMENT_1, "Harbor Coffee", "12 Atlantic Ave", ShipmentStatus.booked));
    save(new Shipment(SHIPMENT_2, "North End Bikes", "88 Hanover St", ShipmentStatus.booked));
  }

  @Override
  public Optional<Shipment> findById(String shipmentId) {
    return Optional.ofNullable(shipments.get(shipmentId));
  }

  @Override
  public Collection<Shipment> findAll() {
    return shipments.values().stream()
        .sorted(Comparator.comparing(Shipment::id))
        .toList();
  }

  @Override
  public Collection<Shipment> findByDriver(UUID driverUserId) {
    return findAll().stream()
        .filter(shipment -> shipment.isAssignedTo(driverUserId))
        .toList();
  }

  @Override
  public Shipment save(Shipment shipment) {
    shipments.put(shipment.id(), shipment);
    return shipment;
  }
}
