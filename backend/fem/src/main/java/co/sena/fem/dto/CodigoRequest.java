package co.sena.fem.dto;

import jakarta.validation.constraints.*;

public record CodigoRequest(
    @NotBlank(message = "Debe ingresar el código")
    @Pattern(regexp = "\\d{6}", message = "El código debe tener 6 dígitos") String codigo
) { }