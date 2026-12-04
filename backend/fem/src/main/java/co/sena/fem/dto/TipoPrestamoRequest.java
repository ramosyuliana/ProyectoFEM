package co.sena.fem.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record TipoPrestamoRequest(
    @NotBlank(message = "El nombre del tipo de préstamo es obligatorio")
    @Size(max = 30, message = "El nombre no puede superar 30 caracteres") String nombre,
    @NotNull(message = "El monto máximo es obligatorio")
    @Positive(message = "El monto máximo debe ser mayor que cero") BigDecimal montoMax,
    @NotNull(message = "El plazo máximo es obligatorio")
    @Positive(message = "El plazo máximo debe ser mayor que cero") Integer plazoMax,
    @NotNull(message = "La tasa es obligatoria")
    @PositiveOrZero(message = "La tasa no puede ser negativa")
    @DecimalMax(value = "100", message = "La tasa mensual no puede superar 100 %") BigDecimal tasa
) { }