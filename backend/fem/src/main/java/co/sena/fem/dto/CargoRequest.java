package co.sena.fem.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record CargoRequest(
    @NotBlank(message = "El nombre del cargo es obligatorio")
    @Size(max = 50, message = "El nombre no puede superar 50 caracteres") String nombre,

    @NotNull(message = "El salario sugerido es obligatorio")
    @Positive(message = "El salario debe ser mayor que cero") BigDecimal salario
) { }