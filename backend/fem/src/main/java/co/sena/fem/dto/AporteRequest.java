package co.sena.fem.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record AporteRequest(
    @NotNull(message = "Debe indicar el empleado") Integer idEmpleado,
    @NotBlank(message = "El período es obligatorio")
    @Pattern(regexp = "^\\d{4}-(0[1-9]|1[0-2])$", message = "El período debe tener el formato AAAA-MM") String periodo,
    @Positive(message = "El valor del aporte debe ser mayor que cero") BigDecimal valor   // opcional: si falta, se usa el aporte mensual
) { }