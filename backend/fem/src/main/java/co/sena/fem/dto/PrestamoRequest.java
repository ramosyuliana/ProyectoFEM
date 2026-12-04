package co.sena.fem.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record PrestamoRequest(
    @NotNull(message = "Debe indicar el empleado") Integer idEmpleado,
    @NotNull(message = "Debe seleccionar el tipo de préstamo") Integer idTipo,
    @NotNull(message = "El monto es obligatorio")
    @Positive(message = "El monto debe ser mayor que cero") BigDecimal monto,
    @NotNull(message = "El plazo es obligatorio")
    @Positive(message = "El plazo debe ser mayor que cero") Integer plazoMeses,
    Boolean descuentaNomina            // RF-12; si no se envía, true
) { }