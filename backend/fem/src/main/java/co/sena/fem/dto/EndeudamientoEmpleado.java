package co.sena.fem.dto;

import java.math.BigDecimal;

public record EndeudamientoEmpleado(Integer idEmpleado, String empleado, BigDecimal salario,
                                    BigDecimal totalCuotas, BigDecimal pctCuotasSalario,
                                    BigDecimal aporteMensual, BigDecimal pctEndeudamiento) { }