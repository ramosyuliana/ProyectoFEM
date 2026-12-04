package co.sena.fem.dto;

import java.math.BigDecimal;

public record ResumenPrestamos(String tipo, String estado, long cantidad, BigDecimal montoTotal) { }