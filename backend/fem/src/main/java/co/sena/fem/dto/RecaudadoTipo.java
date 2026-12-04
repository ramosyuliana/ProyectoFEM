package co.sena.fem.dto;

import java.math.BigDecimal;

public record RecaudadoTipo(String tipoPrestamo, long cuotasDescontadas, BigDecimal totalRecaudado) { }