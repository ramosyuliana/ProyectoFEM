package co.sena.fem.service;

import co.sena.fem.dto.*;
import co.sena.fem.exception.RecursoNoEncontradoException;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.*;
import co.sena.fem.repository.*;
import co.sena.fem.util.Constantes;
import co.sena.fem.util.Formato;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class PrestamoService {

    private final PrestamoRepository prestamos;
    private final PlanPagoRepository planes;
    private final EmpleadoRepository empleados;
    private final AfiliacionRepository afiliaciones;
    private final TipoPrestamoRepository tipos;
    private final AmortizacionService amortizacion;
    private final CapacidadService capacidad;
    private final Clock clock;

    public PrestamoService(PrestamoRepository prestamos, PlanPagoRepository planes, EmpleadoRepository empleados, AfiliacionRepository afiliaciones, TipoPrestamoRepository tipos, AmortizacionService amortizacion, CapacidadService capacidad, Clock clock) {
        this.prestamos = prestamos;
        this.planes = planes;
        this.empleados = empleados;
        this.afiliaciones = afiliaciones;
        this.tipos = tipos;
        this.amortizacion = amortizacion;
        this.capacidad = capacidad;
        this.clock = clock;
    }
    
    

    /** Datos ya validados de una solicitud. */
    private record Solicitud(Empleado empleado, Afiliacion afiliacion, TipoPrestamo tipo, BigDecimal cuota) { }

    /** RN-02, RN-04 y cálculo de cuota (RN-03). No valida RN-05: eso depende de si se simula o se solicita. */
    private Solicitud validarBase(PrestamoRequest r) {
        Empleado e = empleados.findById(r.idEmpleado())
                .orElseThrow(() -> new RecursoNoEncontradoException("El empleado no existe"));
        // RN-02: activo y afiliado
        if (!e.isActivo())
            throw new ReglaNegocioException("Solo un empleado activo puede solicitar un préstamo");
        Afiliacion a = afiliaciones.findByEmpleado_IdEmpleado(e.getIdEmpleado())
                .orElseThrow(() -> new ReglaNegocioException(
                        "Solo un empleado afiliado al fondo puede solicitar un préstamo"));
        TipoPrestamo t = tipos.findById(r.idTipo())
                .orElseThrow(() -> new ReglaNegocioException("El tipo de préstamo seleccionado no existe"));
        // RN-04: monto y plazo dentro de los parámetros del tipo
        if (r.monto().compareTo(t.getMontoMax()) > 0)
            throw new ReglaNegocioException("El monto solicitado supera el máximo permitido para "
                    + t.getNombre() + " (" + Formato.formato(t.getMontoMax()) + ")");
        if (r.plazoMeses() > t.getPlazoMax())
            throw new ReglaNegocioException("El plazo solicitado supera el máximo permitido para "
                    + t.getNombre() + " (" + t.getPlazoMax() + " meses)");
        // RN-03
        BigDecimal cuota = amortizacion.cuota(r.monto(), t.getTasa(), r.plazoMeses());
        return new Solicitud(e, a, t, cuota);
    }

    //Vista previa y simulacion del prestamo: no guarda nada y no lanza error por endeudamiento, lo informa. 
    @Transactional(readOnly = true)
    public SimulacionResponse simular(PrestamoRequest r) {
        Solicitud s = validarBase(r);
        List<CuotaCalculada> plan = amortizacion.plan(r.monto(), s.tipo().getTasa(), r.plazoMeses(),
                LocalDate.now(clock));
        BigDecimal total = plan.stream().map(CuotaCalculada::valorCuota).reduce(BigDecimal.ZERO, BigDecimal::add);
        Capacidad cap = capacidad.calcular(s.empleado(), s.afiliacion().getAporteMensual(), s.cuota());
        return new SimulacionResponse(s.cuota(), total, total.subtract(r.monto()), s.tipo().getTasa(), cap, plan);
    }

    /** RF-09 + RF-10 + RF-11 + RF-12. Guarda el préstamo en 'solicitado' con su plan de pagos. */
    @Transactional
    public Prestamo solicitar(PrestamoRequest r) {
        Solicitud s = validarBase(r);
        // RN-05
        capacidad.validar(s.empleado(), s.afiliacion().getAporteMensual(), s.cuota());

        LocalDate hoy = LocalDate.now(clock);
        Prestamo p = new Prestamo();
        p.setEmpleado(s.empleado());
        p.setTipo(s.tipo());
        p.setMonto(r.monto());
        p.setPlazoMeses(r.plazoMeses());
        p.setTasa(s.tipo().getTasa());                      // copia la tasa vigente al momento de solicitar
        p.setCuotaMensual(s.cuota());
        p.setDescuentaNomina(resolverDescuento(s.tipo(), r.descuentaNomina()));
        p.setEstado(Constantes.SOLICITADO);
        p.setFechaSolicitud(hoy);
        prestamos.save(p);

        List<PlanPago> filas = new ArrayList<>();
        for (CuotaCalculada c : amortizacion.plan(r.monto(), p.getTasa(), r.plazoMeses(), hoy)) {
            PlanPago pp = new PlanPago();
            pp.setPrestamo(p);
            pp.setNumero(c.numero());
            pp.setFechaVencimiento(c.fechaVencimiento());
            pp.setValorCuota(c.valorCuota());
            pp.setInteres(c.interes());
            pp.setAbonoCapital(c.abonoCapital());
            pp.setSaldo(c.saldo());
            pp.setEstado(Constantes.CUOTA_PENDIENTE);
            filas.add(pp);
        }
        planes.saveAll(filas);
        return p;
    }

    /** RF-12: marcar o desmarcar el descuento por nómina (libranza). Una libranza siempre se descuenta. */
    @Transactional
    public Prestamo cambiarDescuentoNomina(Integer id, boolean descuenta) {
        Prestamo p = obtener(id);
        if (!Constantes.SOLICITADO.equals(p.getEstado()) && !Constantes.APROBADO.equals(p.getEstado()))
            throw new ReglaNegocioException("Solo se puede cambiar el descuento por nómina antes de iniciar el pago");
        p.setDescuentaNomina(resolverDescuento(p.getTipo(), descuenta));
        return prestamos.save(p);
    }

    private boolean resolverDescuento(TipoPrestamo tipo, Boolean pedido) {
        if ("libranza".equalsIgnoreCase(tipo.getNombre())) return true;
        return pedido == null || pedido;
    }

    @Transactional(readOnly = true)
    public List<Prestamo> listar(String estado, Integer idEmpleado) {
        return prestamos.filtrar(estado == null || estado.isBlank() ? null : estado, idEmpleado);
    }

    @Transactional(readOnly = true)
    public Prestamo obtener(Integer id) {
        return prestamos.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("El préstamo no existe"));
    }

    /** RF-11. */
    @Transactional(readOnly = true)
    public List<PlanPago> planPago(Integer id) {
        obtener(id);
        return planes.findByPrestamo_IdPrestamoOrderByNumero(id);
    }
}