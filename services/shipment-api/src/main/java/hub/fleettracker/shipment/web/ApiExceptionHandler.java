package hub.fleettracker.shipment.web;

import hub.fleettracker.shipment.service.AssignmentNotPermittedException;
import hub.fleettracker.shipment.service.ShipmentNotFoundException;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authorization.AuthorizationDeniedException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

@RestControllerAdvice
public class ApiExceptionHandler {

  @ExceptionHandler(ShipmentNotFoundException.class)
  ResponseEntity<ProblemDetails> notFound(ShipmentNotFoundException ex, HttpServletRequest request) {
    return ResponseEntity.status(HttpStatus.NOT_FOUND)
        .contentType(MediaType.APPLICATION_PROBLEM_JSON)
        .body(new ProblemDetails(
            "https://fleet-tracker.local/problems/shipment-not-found",
            "Shipment not found",
            404,
            ex.getMessage(),
            request.getRequestURI(),
            ex.getShipmentId(),
            null,
            null,
            null,
            "SHIPMENT_NOT_FOUND"));
  }

  @ExceptionHandler(AssignmentNotPermittedException.class)
  ResponseEntity<ProblemDetails> assignmentNotPermitted(
      AssignmentNotPermittedException ex,
      HttpServletRequest request
  ) {
    return ResponseEntity.status(HttpStatus.FORBIDDEN)
        .contentType(MediaType.APPLICATION_PROBLEM_JSON)
        .body(new ProblemDetails(
            "https://fleet-tracker.local/problems/assignment-not-permitted",
            "Assignment not permitted",
            403,
            ex.getMessage(),
            request.getRequestURI(),
            ex.getShipmentId(),
            ex.getCallerUserId(),
            ex.getCallerRoles(),
            ex.getAssignedDriverUserId(),
            ex.getReasonCode()));
  }

  @ExceptionHandler({AccessDeniedException.class, AuthorizationDeniedException.class})
  ResponseEntity<ProblemDetails> accessDenied(RuntimeException ex, HttpServletRequest request) {
    return ResponseEntity.status(HttpStatus.FORBIDDEN)
        .contentType(MediaType.APPLICATION_PROBLEM_JSON)
        .body(new ProblemDetails(
            "https://fleet-tracker.local/problems/access-denied",
            "Access denied",
            403,
            ex.getMessage() == null ? "Access denied" : ex.getMessage(),
            request.getRequestURI(),
            null,
            null,
            null,
            null,
            "ACCESS_DENIED"));
  }

  @ExceptionHandler(IllegalArgumentException.class)
  ResponseEntity<ProblemDetails> badRequest(IllegalArgumentException ex, HttpServletRequest request) {
    return ResponseEntity.status(HttpStatus.BAD_REQUEST)
        .contentType(MediaType.APPLICATION_PROBLEM_JSON)
        .body(new ProblemDetails(
            "https://fleet-tracker.local/problems/bad-request",
            "Bad request",
            400,
            ex.getMessage(),
            request.getRequestURI(),
            null,
            null,
            null,
            null,
            "BAD_REQUEST"));
  }

  @ExceptionHandler(MethodArgumentNotValidException.class)
  ResponseEntity<ProblemDetails> validation(MethodArgumentNotValidException ex, HttpServletRequest request) {
    String detail = ex.getBindingResult().getFieldErrors().stream()
        .findFirst()
        .map(err -> err.getField() + " " + err.getDefaultMessage())
        .orElse("Validation failed");
    return ResponseEntity.status(HttpStatus.BAD_REQUEST)
        .contentType(MediaType.APPLICATION_PROBLEM_JSON)
        .body(new ProblemDetails(
            "https://fleet-tracker.local/problems/validation",
            "Validation failed",
            400,
            detail,
            request.getRequestURI(),
            null,
            null,
            null,
            null,
            "VALIDATION_FAILED"));
  }
}
