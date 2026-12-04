package co.sena.fem.service;

import co.sena.fem.dto.AfiliacionRequest;
import co.sena.fem.dto.EstadoCuentaResponse;
import co.sena.fem.exception.RecursoNoEncontradoException;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Afiliacion;
import co.sena.fem.model.Empleado;
import co.sena.fem.model.Prestamo;
import co.sena.fem.repository.AfiliacionRepository;
import co.sena.fem.repository.EmpleadoRepository;
import co.sena.fem.repository.PlanPagoRepository;
import co.sena.fem.repository.PrestamoRepository;
import co.sena.fem.util.Constantes;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AfiliacionService {

    private final AfiliacionRepository afiliaciones;
    private final EmpleadoRepository empleados;
    private final PrestamoRepository prestamos;
    private final PlanPagoRepository planes;
    private final CapacidadService capacidad;
    private final Clock clock;

    public AfiliacionService(AfiliacionRepository afiliaciones, EmpleadoRepository empleados, PrestamoRepository prestamos, PlanPagoRepository planes, CapacidadService capacidad, Clock clock) {
        this.afiliaciones = afiliaciones;
        this.empleados = empleados;
        this.prestamos = prestamos;
        this.planes = planes;
        this.capacidad = capacidad;
        this.clock = clock;
    }
    
    

    //Registra una afiliacion
    @Transactional
    public Afiliacion afiliar(AfiliacionRequest r) {
        Empleado e = empleados.findById(r.idEmpleado())
                .orElseThrow(() -> new RecursoNoEncontradoException("El empleado no existe"));
        if (!e.isActivo())
            throw new ReglaNegocioException("Solo un empleado activo puede afiliarse al fondo");
        if (afiliaciones.existsByEmpleado_IdEmpleado(e.getIdEmpleado()))
            throw new ReglaNegocioException("El empleado ya está afiliado al fondo");
        capacidad.validar(e, r.aporteMensual(), BigDecimal.ZERO);   // el aporte no puede pasar del 50 % del salario

        Afiliacion a = new Afiliacion();
        a.setEmpleado(e);
        a.setAporteMensual(r.aporteMensual());
        a.setFechaAfiliacion(r.fechaAfiliacion() != null ? r.fechaAfiliacion() : LocalDate.now(clock));
        a.setSaldoAhorro(BigDecimal.ZERO);
        return afiliaciones.save(a);
    }

    //Lista las afiliaciones
    @Transactional(readOnly = true)
    public List<Afiliacion> listar() { return afiliaciones.findAll(); }

    //Busca las afiliaciones por empleado
    @Transactional(readOnly = true)
    public Afiliacion obtenerPorEmpleado(Integer idEmpleado) {
        return afiliaciones.findByEmpleado_IdEmpleado(idEmpleado)
                .orElseThrow(() -> new ReglaNegocioException("El empleado no está afiliado al fondo"));
    }

    //Actualiza la cuota fija de una afiliado 
    @Transactional
    public Afiliacion cambiarAporte(Integer idEmpleado, BigDecimal nuevoAporte) {
        Afiliacion a = obtenerPorEmpleado(idEmpleado);
        capacidad.validar(a.getEmpleado(), nuevoAporte, BigDecimal.ZERO);
        a.setAporteMensual(nuevoAporte);
        return afiliaciones.save(a);
    }

    //Arma el reporte general del estado de cuenta 
    @Transactional(readOnly = true)
    public EstadoCuentaResponse estadoCuenta(Integer idEmpleado) {
        Afiliacion a = obtenerPorEmpleado(idEmpleado);
        List<EstadoCuentaResponse.PrestamoResumen> vigentes = prestamos
                .findByEmpleado_IdEmpleadoAndEstadoInOrderByIdPrestamo(idEmpleado, Constantes.VIGENTES)
                .stream().map(this::resumen).toList();
        return new EstadoCuentaResponse(idEmpleado, a.getEmpleado().nombreCompleto(), a.getFechaAfiliacion(),
                a.getAporteMensual(), a.getSaldoAhorro(), vigentes);
    }

    //Calcula el avance de cada credito
    private EstadoCuentaResponse.PrestamoResumen resumen(Prestamo p) {
        return new EstadoCuentaResponse.PrestamoResumen(p.getIdPrestamo(), p.getTipo().getNombre(), p.getMonto(),
                p.getCuotaMensual(), p.getEstado(),
                planes.countByPrestamo_IdPrestamoAndEstado(p.getIdPrestamo(), Constantes.CUOTA_PAGADA),
                planes.countByPrestamo_IdPrestamoAndEstado(p.getIdPrestamo(), Constantes.CUOTA_PENDIENTE));
    }
}