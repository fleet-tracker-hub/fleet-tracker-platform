package hub.fleettracker.shipment.service;

import hub.fleettracker.shipment.domain.Shipment;
import java.util.Collection;
import java.util.Optional;
import java.util.UUID;

public interface ShipmentRepository {

  Optional<Shipment> findById(String shipmentId);

  Collection<Shipment> findAll();

  Collection<Shipment> findByDriver(UUID driverUserId);

  Shipment save(Shipment shipment);
}
