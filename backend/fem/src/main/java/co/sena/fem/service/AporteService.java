package co.sena.fem.service;

import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Afiliacion;
import co.sena.fem.model.Aporte;
import co.sena.fem.repository.AfiliacionRepository;
import co.sena.fem.repository.AporteRepository;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AporteService {

    private final AporteRepository aportes;
    private final AfiliacionRepository afiliaciones;
    private final Clock clock;

    public AporteService(AporteRepository aportes, AfiliacionRepository afiliaciones, Clock clock) {
        this.aportes = aportes;
        this.afiliaciones = afiliaciones;
        this.clock = clock;
    }
    

    //Registra el aporte Y actualiza el saldo en UNA sola transacción. 
    @Transactional
    public Aporte registrar(Integer idEmpleado, String periodo, BigDecimal valor) {
        Afiliacion a = afiliaciones.findByEmpleado_IdEmpleado(idEmpleado)
                .orElseThrow(() -> new ReglaNegocioException("El empleado no está afiliado al fondo"));
        if (!a.getEmpleado().isActivo())
            throw new ReglaNegocioException("No se pueden registrar aportes de un empleado inactivo");
        if (aportes.existsByAfiliacion_IdAfiliacionAndPeriodo(a.getIdAfiliacion(), periodo))
            throw new ReglaNegocioException("Ya se registró el aporte del período " + periodo);
        return guardar(a, periodo, valor != null ? valor : a.getAporteMensual());
    }

    // Registra el aporte del período si todavía no se había registrado a mano. 
    @Transactional
    public void registrarDesdeNomina(Afiliacion a, String periodo) {
        if (!aportes.existsByAfiliacion_IdAfiliacionAndPeriodo(a.getIdAfiliacion(), periodo)) {
            guardar(a, periodo, a.getAporteMensual());
        }
    }

    //Consulta los movimientos realizados 
    @Transactional(readOnly = true)
    public List<Aporte> historial(Integer idEmpleado) {
        Afiliacion a = afiliaciones.findByEmpleado_IdEmpleado(idEmpleado)
                .orElseThrow(() -> new ReglaNegocioException("El empleado no está afiliado al fondo"));
        return aportes.findByAfiliacion_IdAfiliacionOrderByPeriodoDesc(a.getIdAfiliacion());
    }

    
    private Aporte guardar(Afiliacion a, String periodo, BigDecimal valor) {
        Aporte ap = new Aporte();
        ap.setAfiliacion(a);
        ap.setPeriodo(periodo);
        ap.setValor(valor);
        ap.setFechaRegistro(LocalDateTime.now(clock));
        aportes.save(ap);
        a.setSaldoAhorro(a.getSaldoAhorro().add(valor));
        afiliaciones.save(a);
        return ap;
    }
}