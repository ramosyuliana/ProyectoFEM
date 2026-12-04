package co.sena.fem.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

public record CuotaCalculada(int numero, LocalDate fechaVencimiento, BigDecimal valorCuota,
                             BigDecimal interes, BigDecimal abonoCapital, BigDecimal saldo) { }