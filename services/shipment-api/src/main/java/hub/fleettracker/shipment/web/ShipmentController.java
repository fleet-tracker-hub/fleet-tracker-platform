package hub.fleettracker.shipment.web;

import hub.fleettracker.shipment.security.SecuritySupport;
import hub.fleettracker.shipment.service.ShipmentService;
import hub.fleettracker.shipment.web.dto.AssignShipmentRequest;
import hub.fleettracker.shipment.web.dto.AssignShipmentResponse;
import hub.fleettracker.shipment.web.dto.ShipmentResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/v1/shipments")
public class ShipmentController {

  private final ShipmentService shipmentService;

  public ShipmentController(ShipmentService shipmentService) {
    this.shipmentService = shipmentService;
  }

  @PostMapping("/{shipmentId}/assignment")
  @ResponseStatus(HttpStatus.OK)
  AssignShipmentResponse assign(
      @PathVariable String shipmentId,
      @Valid @RequestBody AssignShipmentRequest request
  ) {
    return shipmentService.assign(shipmentId, request, SecuritySupport.currentUser());
  }

  @GetMapping("/{shipmentId}")
  ShipmentResponse get(@PathVariable String shipmentId) {
    return shipmentService.getShipment(shipmentId, SecuritySupport.currentUser());
  }

  @PostMapping("/{shipmentId}/delivery-actions/arrive")
  ShipmentResponse arrive(@PathVariable String shipmentId) {
    return shipmentService.markArrived(shipmentId, SecuritySupport.currentUser());
  }
}
