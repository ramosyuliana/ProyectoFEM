package co.sena.fem.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record CambioAporteRequest(
    @NotNull(message = "El aporte mensual es obligatorio")
    @Positive(message = "El aporte mensual debe ser mayor que cero") BigDecimal aporteMensual
) { }