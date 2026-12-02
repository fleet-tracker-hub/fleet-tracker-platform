package hub.fleettracker.shipment.service;

import hub.fleettracker.shipment.domain.Assignment;
import hub.fleettracker.shipment.domain.Shipment;
import hub.fleettracker.shipment.security.DemoUsers;
import hub.fleettracker.shipment.security.FleetUser;
import hub.fleettracker.shipment.web.dto.AssignShipmentRequest;
import hub.fleettracker.shipment.web.dto.AssignShipmentResponse;
import hub.fleettracker.shipment.web.dto.AssignmentResponse;
import hub.fleettracker.shipment.web.dto.DriverQueueResponse;
import hub.fleettracker.shipment.web.dto.QueueItemResponse;
import hub.fleettracker.shipment.web.dto.ShipmentResponse;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;

@Service
public class ShipmentService {

  private final ShipmentRepository repository;
  private final Clock clock;

  public ShipmentService(ShipmentRepository repository, Clock clock) {
    this.repository = repository;
    this.clock = clock;
  }

  public AssignShipmentResponse assign(String shipmentId, AssignShipmentRequest request, FleetUser caller) {
    requireDispatcher(caller);
    requireKnownDriver(request.driverUserId());

    Shipment shipment = requireShipment(shipmentId);
    Assignment assignment = new Assignment(
        request.vehicleId(),
        request.driverUserId(),
        Instant.now(clock),
        caller.id());
    shipment.assign(assignment);
    repository.save(shipment);

    List<QueueItemResponse> queueItems = queueItemsForDriver(request.driverUserId());
    int position = queueItems.stream()
        .filter(item -> item.shipmentId().equals(shipmentId))
        .map(QueueItemResponse::sequence)
        .findFirst()
        .orElse(1);

    return new AssignShipmentResponse(
        shipment.id(),
        shipment.status().name(),
        toAssignmentResponse(shipment.assignment()),
        new AssignShipmentResponse.DriverQueueSnippet(request.driverUserId(), position, queueItems));
  }

  public ShipmentResponse getShipment(String shipmentId, FleetUser caller) {
    Shipment shipment = requireShipment(shipmentId);
    assertCanReadOrMutate(shipment, caller, "retrieve");
    return toShipmentResponse(shipment);
  }

  public ShipmentResponse markArrived(String shipmentId, FleetUser caller) {
    Shipment shipment = requireShipment(shipmentId);
    assertCanReadOrMutate(shipment, caller, "mutate");
    shipment.markArrived();
    repository.save(shipment);
    return toShipmentResponse(shipment);
  }

  public DriverQueueResponse driverQueue(FleetUser caller) {
    List<QueueItemResponse> items = queueItemsForDriver(caller.id());
    return new DriverQueueResponse(caller.id(), Instant.now(clock), items);
  }

  private void assertCanReadOrMutate(Shipment shipment, FleetUser caller, String action) {
    if (caller.isAdmin()) {
      return;
    }
    if (shipment.isAssignedTo(caller.id())) {
      return;
    }
    UUID assignedDriver = shipment.assignment() == null ? null : shipment.assignment().driverUserId();
    String verb = "retrieve".equals(action) ? "retrieve" : "mutate";
    throw new AssignmentNotPermittedException(
        shipment.id(),
        caller.id(),
        caller.roles(),
        assignedDriver,
        "NOT_ASSIGNED_DRIVER",
        "Caller is authenticated as a driver but is not assigned to shipment "
            + shipment.id()
            + " and cannot "
            + verb
            + " it.");
  }

  private void requireDispatcher(FleetUser caller) {
    if (!caller.isAdmin()) {
      throw new AssignmentNotPermittedException(
          null,
          caller.id(),
          caller.roles(),
          null,
          "DISPATCHER_REQUIRED",
          "Only a dispatcher/admin may assign a shipment.");
    }
  }

  private void requireKnownDriver(UUID driverUserId) {
    DemoUsers.find(driverUserId)
        .filter(user -> !user.isAdmin())
        .orElseThrow(() -> new IllegalArgumentException("Unknown driver user id: " + driverUserId));
  }

  private Shipment requireShipment(String shipmentId) {
    return repository.findById(shipmentId)
        .orElseThrow(() -> new ShipmentNotFoundException(shipmentId));
  }

  private List<QueueItemResponse> queueItemsForDriver(UUID driverUserId) {
    List<Shipment> assigned = new ArrayList<>(repository.findByDriver(driverUserId));
    List<QueueItemResponse> items = new ArrayList<>();
    int sequence = 1;
    for (Shipment shipment : assigned) {
      items.add(new QueueItemResponse(
          shipment.id(),
          sequence++,
          shipment.status().name(),
          shipment.customerName(),
          shipment.stopLabel(),
          shipment.assignment() == null ? null : shipment.assignment().vehicleId()));
    }
    return items;
  }

  private static AssignmentResponse toAssignmentResponse(Assignment assignment) {
    return new AssignmentResponse(
        assignment.vehicleId(),
        assignment.driverUserId(),
        assignment.assignedAt(),
        assignment.assignedByUserId());
  }

  private static ShipmentResponse toShipmentResponse(Shipment shipment) {
    AssignmentResponse assignment = shipment.assignment() == null
        ? null
        : toAssignmentResponse(shipment.assignment());
    return new ShipmentResponse(
        shipment.id(),
        shipment.status().name(),
        shipment.customerName(),
        shipment.stopLabel(),
        assignment);
  }
}
