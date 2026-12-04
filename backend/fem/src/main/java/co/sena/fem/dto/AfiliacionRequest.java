package co.sena.fem.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;

public record AfiliacionRequest(
    @NotNull(message = "Debe indicar el empleado") Integer idEmpleado,
    @NotNull(message = "El aporte mensual es obligatorio")
    @Positive(message = "El aporte mensual debe ser mayor que cero") BigDecimal aporteMensual,
    LocalDate fechaAfiliacion          // si no se envía, se usa la fecha de hoy
) { }