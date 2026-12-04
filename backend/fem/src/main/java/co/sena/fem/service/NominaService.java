package co.sena.fem.service;

import co.sena.fem.dto.NominaResultado;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.*;
import co.sena.fem.repository.*;
import co.sena.fem.util.Constantes;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

// aporte al fondo + cuota de los préstamos APROBADOS (con las dos firmas). */
@Service
public class NominaService {

    private final EmpleadoRepository empleados;
    private final AfiliacionRepository afiliaciones;
    private final PrestamoRepository prestamos;
    private final PlanPagoRepository planes;
    private final DescuentoNominaRepository descuentos;
    private final FirmaRepository firmas;
    private final AporteService aporteService;
    private final Clock clock;

    public NominaService(EmpleadoRepository empleados, AfiliacionRepository afiliaciones, PrestamoRepository prestamos, PlanPagoRepository planes, DescuentoNominaRepository descuentos, FirmaRepository firmas, AporteService aporteService, Clock clock) {
        this.empleados = empleados;
        this.afiliaciones = afiliaciones;
        this.prestamos = prestamos;
        this.planes = planes;
        this.descuentos = descuentos;
        this.firmas = firmas;
        this.aporteService = aporteService;
        this.clock = clock;
    }
    
   

    @Transactional
    public NominaResultado generar(String periodo) {
        if (periodo == null || !periodo.matches(Constantes.REGEX_PERIODO))
            throw new ReglaNegocioException("El período debe tener el formato AAAA-MM (ejemplo: 2026-12)");
        if (descuentos.existsByPeriodo(periodo))
            throw new ReglaNegocioException("La nómina del período " + periodo + " ya fue generada");

        LocalDate finDeMes = YearMonth.parse(periodo).atEndOfMonth();
        LocalDateTime ahora = LocalDateTime.now(clock);
        int procesados = 0, nAporte = 0, nCuota = 0;
        BigDecimal totAporte = BigDecimal.ZERO, totCuota = BigDecimal.ZERO;

        for (Empleado e : empleados.findByActivoTrueOrderByApellidosAscNombresAsc()) {
            Optional<Afiliacion> afi = afiliaciones.findByEmpleado_IdEmpleado(e.getIdEmpleado());
            if (afi.isEmpty()) continue;                          // solo afiliados
            procesados++;

            // 1) aporte al fondo (y se registra en el historial de aportes / saldo de ahorro)
            Afiliacion a = afi.get();
            descuentos.save(nuevo(e, null, null, periodo, Constantes.CONCEPTO_APORTE, a.getAporteMensual(), ahora));
            aporteService.registrarDesdeNomina(a, periodo);
            nAporte++;
            totAporte = totAporte.add(a.getAporteMensual());

            // 2) cuota de cada préstamo aprobado / en pago marcado para descuento por nómina
            List<Prestamo> lista = prestamos
                    .findByEmpleado_IdEmpleadoAndEstadoInAndDescuentaNominaTrueOrderByIdPrestamo(
                            e.getIdEmpleado(), Constantes.DESCONTABLES);
            for (Prestamo p : lista) {
                if (!tieneLasDosFirmas(p)) continue;              // RN-09 (defensa extra)
                Optional<PlanPago> sig = planes
                        .findFirstByPrestamo_IdPrestamoAndEstadoAndFechaVencimientoLessThanEqualOrderByNumero(
                                p.getIdPrestamo(), Constantes.CUOTA_PENDIENTE, finDeMes);
                if (sig.isEmpty()) continue;                      // aún no le toca cuota en este período
                PlanPago cuota = sig.get();

                descuentos.save(nuevo(e, p, cuota, periodo, Constantes.CONCEPTO_CUOTA, cuota.getValorCuota(), ahora));
                cuota.setEstado(Constantes.CUOTA_PAGADA);
                planes.save(cuota);

                boolean quedanPendientes =
                        planes.countByPrestamo_IdPrestamoAndEstado(p.getIdPrestamo(), Constantes.CUOTA_PENDIENTE) > 0;
                p.setEstado(quedanPendientes ? Constantes.EN_PAGO : Constantes.PAGADO);
                prestamos.save(p);
                nCuota++;
                totCuota = totCuota.add(cuota.getValorCuota());
            }
        }
        if (procesados == 0)
            throw new ReglaNegocioException("No hay empleados activos afiliados al fondo para generar la nómina");
        return new NominaResultado(periodo, procesados, nAporte, nCuota, totAporte, totCuota, totAporte.add(totCuota));
    }

    @Transactional(readOnly = true)
    public List<String> periodos() { return descuentos.periodos(); }

    private boolean tieneLasDosFirmas(Prestamo p) {
        return firmas.existsByDocTipoAndReferenciaIdAndFirmanteAndEstado(
                    Constantes.DOC_PRESTAMO, p.getIdPrestamo(), Constantes.EMPLEADO, Constantes.FIRMA_FIRMADO)
            && firmas.existsByDocTipoAndReferenciaIdAndFirmanteAndEstado(
                    Constantes.DOC_PRESTAMO, p.getIdPrestamo(), Constantes.GERENTE, Constantes.FIRMA_FIRMADO);
    }

    private DescuentoNomina nuevo(Empleado e, Prestamo p, PlanPago plan, String periodo, String concepto,
                                  BigDecimal valor, LocalDateTime ahora) {
        DescuentoNomina d = new DescuentoNomina();
        d.setEmpleado(e);
        d.setPrestamo(p);
        d.setPlan(plan);
        d.setPeriodo(periodo);
        d.setConcepto(concepto);
        d.setValor(valor);
        d.setFechaGeneracion(ahora);
        return d;
    }
}