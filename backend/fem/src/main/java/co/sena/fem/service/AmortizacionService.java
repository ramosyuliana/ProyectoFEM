package co.sena.fem.service;

import co.sena.fem.dto.CuotaCalculada;
import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.ArrayList;
import java.util.List;
import org.springframework.stereotype.Service;


@Service
public class AmortizacionService {

    private static final MathContext MC = MathContext.DECIMAL128;

    //Calculo mensual de cuota 
    public BigDecimal cuota(BigDecimal monto, BigDecimal tasaMensualPct, int n) {
        if (n <= 0) throw new IllegalArgumentException("El plazo debe ser mayor que cero");
        BigDecimal i = tasaMensualPct.divide(BigDecimal.valueOf(100), MC);
        if (i.signum() == 0) {
            return monto.divide(BigDecimal.valueOf(n), 2, RoundingMode.HALF_UP);   // tasa 0: cuota = monto / n
        }
        BigDecimal factor = BigDecimal.ONE.subtract(
                BigDecimal.ONE.divide(BigDecimal.ONE.add(i).pow(n, MC), MC));
        return monto.multiply(i).divide(factor, MC).setScale(2, RoundingMode.HALF_UP);
    }

    // Plan de pagos mes a mes. La última cuota se ajusta para que el saldo final sea exactamente 0. 
    public List<CuotaCalculada> plan(BigDecimal monto, BigDecimal tasaMensualPct, int n, LocalDate fechaSolicitud) {
        BigDecimal i = tasaMensualPct.divide(BigDecimal.valueOf(100), MC);
        BigDecimal cuota = cuota(monto, tasaMensualPct, n);
        BigDecimal saldo = monto.setScale(2, RoundingMode.HALF_UP);
        List<CuotaCalculada> plan = new ArrayList<>(n);
        YearMonth base = YearMonth.from(fechaSolicitud);

        for (int k = 1; k <= n; k++) {
            BigDecimal interes = saldo.multiply(i).setScale(2, RoundingMode.HALF_UP);
            BigDecimal abono;
            BigDecimal valor;
            if (k == n) {                       // ajuste de la última cuota
                abono = saldo;
                valor = abono.add(interes);
            } else {
                abono = cuota.subtract(interes);
                valor = cuota;
            }
            saldo = saldo.subtract(abono);
            plan.add(new CuotaCalculada(k, base.plusMonths(k).atEndOfMonth(), valor, interes, abono, saldo));
        }
        return plan;
    }
}