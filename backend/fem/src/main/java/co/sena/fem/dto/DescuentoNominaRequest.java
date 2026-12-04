package co.sena.fem.dto;

import jakarta.validation.constraints.NotNull;

public record DescuentoNominaRequest(
    @NotNull(message = "Indique si el préstamo se descuenta por nómina") Boolean descuentaNomina
) { }