package hub.fleettracker.shipment.web;

import hub.fleettracker.shipment.security.SecuritySupport;
import hub.fleettracker.shipment.service.ShipmentService;
import hub.fleettracker.shipment.web.dto.DriverQueueResponse;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/v1/drivers")
public class DriverController {

  private final ShipmentService shipmentService;

  public DriverController(ShipmentService shipmentService) {
    this.shipmentService = shipmentService;
  }

  @GetMapping("/me/queue")
  DriverQueueResponse myQueue() {
    return shipmentService.driverQueue(SecuritySupport.currentUser());
  }
}
