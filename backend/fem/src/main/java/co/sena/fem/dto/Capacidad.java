package co.sena.fem.dto;

import java.math.BigDecimal;

/** Resultado del chequeo de endeudamiento (RN-05). */
public record Capacidad(BigDecimal salario, BigDecimal limite, BigDecimal aporteMensual,
                        BigDecimal cuotasVigentes, BigDecimal cuotaNueva, BigDecimal totalComprometido,
                        boolean cumple) { }