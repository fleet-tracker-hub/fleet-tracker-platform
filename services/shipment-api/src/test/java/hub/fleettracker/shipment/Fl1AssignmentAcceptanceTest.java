package hub.fleettracker.shipment;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import hub.fleettracker.shipment.security.DemoUsers;
import hub.fleettracker.shipment.service.InMemoryShipmentRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
class Fl1AssignmentAcceptanceTest {

  @Autowired
  MockMvc mockMvc;

  @Test
  void assignedDriverCanReadAndUpdate_secondDriverCannot() throws Exception {
    String assignBody = """
        {
          "vehicleId": "%s",
          "driverUserId": "%s",
          "notes": "Priority stop"
        }
        """.formatted(InMemoryShipmentRepository.VEHICLE_1, DemoUsers.DRIVER_AVERY);

    mockMvc.perform(post("/v1/shipments/{id}/assignment", InMemoryShipmentRepository.SHIPMENT_1)
            .header(HttpHeaders.AUTHORIZATION, bearer(DemoUsers.ADMIN))
            .contentType(MediaType.APPLICATION_JSON)
            .content(assignBody))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("assigned"))
        .andExpect(jsonPath("$.assignment.driverUserId").value(DemoUsers.DRIVER_AVERY.toString()))
        .andExpect(jsonPath("$.queue.items[0].shipmentId").value(InMemoryShipmentRepository.SHIPMENT_1));

    mockMvc.perform(get("/v1/shipments/{id}", InMemoryShipmentRepository.SHIPMENT_1)
            .header(HttpHeaders.AUTHORIZATION, bearer(DemoUsers.DRIVER_AVERY)))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.assignment.driverUserId").value(DemoUsers.DRIVER_AVERY.toString()));

    mockMvc.perform(get("/v1/shipments/{id}", InMemoryShipmentRepository.SHIPMENT_1)
            .header(HttpHeaders.AUTHORIZATION, bearer(DemoUsers.DRIVER_JORDAN)))
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.reasonCode").value("NOT_ASSIGNED_DRIVER"))
        .andExpect(jsonPath("$.callerUserId").value(DemoUsers.DRIVER_JORDAN.toString()))
        .andExpect(jsonPath("$.assignedDriverUserId").value(DemoUsers.DRIVER_AVERY.toString()));

    mockMvc.perform(post("/v1/shipments/{id}/delivery-actions/arrive", InMemoryShipmentRepository.SHIPMENT_1)
            .header(HttpHeaders.AUTHORIZATION, bearer(DemoUsers.DRIVER_JORDAN)))
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.reasonCode").value("NOT_ASSIGNED_DRIVER"));

    mockMvc.perform(post("/v1/shipments/{id}/delivery-actions/arrive", InMemoryShipmentRepository.SHIPMENT_1)
            .header(HttpHeaders.AUTHORIZATION, bearer(DemoUsers.DRIVER_AVERY)))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("arrived"));

    mockMvc.perform(get("/v1/drivers/me/queue")
            .header(HttpHeaders.AUTHORIZATION, bearer(DemoUsers.DRIVER_AVERY)))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.items[0].shipmentId").value(InMemoryShipmentRepository.SHIPMENT_1));
  }

  private static String bearer(java.util.UUID userId) {
    return "Bearer " + userId;
  }
}
