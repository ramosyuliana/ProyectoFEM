package co.sena.fem.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record EstadoCuentaResponse(Integer idEmpleado, String afiliado, LocalDate fechaAfiliacion,
                                   BigDecimal aporteMensual, BigDecimal saldoAhorro,
                                   List<PrestamoResumen> prestamosVigentes) {
    public record PrestamoResumen(Integer idPrestamo, String tipo, BigDecimal monto, BigDecimal cuotaMensual,
                                  String estado, long cuotasPagadas, long cuotasPendientes) { }
}