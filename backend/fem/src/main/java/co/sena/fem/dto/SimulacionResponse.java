package co.sena.fem.dto;

import java.math.BigDecimal;
import java.util.List;

public record SimulacionResponse(BigDecimal cuotaMensual, BigDecimal totalAPagar, BigDecimal totalIntereses,
                                 BigDecimal tasaMensual, Capacidad capacidad, List<CuotaCalculada> plan) { }