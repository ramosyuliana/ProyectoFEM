package co.sena.fem.dto;

import java.math.BigDecimal;

public record NominaResultado(String periodo, int empleadosProcesados, int descuentosAporte,
                              int descuentosCuota, BigDecimal totalAportes, BigDecimal totalCuotas,
                              BigDecimal totalDescontado) { }