package co.sena.fem.service;

import co.sena.fem.dto.ActualizacionResponse;
import co.sena.fem.dto.EmpleadoRequest;
import co.sena.fem.exception.RecursoNoEncontradoException;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.ActualizacionDatos;
import co.sena.fem.model.Empleado;
import co.sena.fem.model.Usuario;
import co.sena.fem.repository.ActualizacionDatosRepository;
import co.sena.fem.repository.CargoRepository;
import co.sena.fem.repository.EmpleadoRepository;
import co.sena.fem.repository.UsuarioRepository;
import co.sena.fem.service.OtpService.OtpEnviado;
import co.sena.fem.util.Constantes;
import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


@Service

public class ActualizacionService {

    private final ActualizacionDatosRepository actualizaciones;
    private final EmpleadoService empleadoService;
    private final EmpleadoRepository empleados;
    private final CargoRepository cargos;
    private final UsuarioRepository usuarios;
    private final OtpService otp;
    private final Clock clock;

    public ActualizacionService(ActualizacionDatosRepository actualizaciones, EmpleadoService empleadoService, EmpleadoRepository empleados, CargoRepository cargos, UsuarioRepository usuarios, OtpService otp, Clock clock) {
        this.actualizaciones = actualizaciones;
        this.empleadoService = empleadoService;
        this.empleados = empleados;
        this.cargos = cargos;
        this.usuarios = usuarios;
        this.otp = otp;
        this.clock = clock;
    }

   //Solicitud de cambios de datos e envio de codigo 
    @Transactional
    public ActualizacionResponse solicitar(Integer idEmpleado, EmpleadoRequest r, Integer idUsuario) {
        Empleado e = empleadoService.obtener(idEmpleado);
        if (!e.isActivo())
            throw new ReglaNegocioException("No se pueden actualizar los datos de un empleado inactivo");
     
        if (!cargos.existsById(r.cargoId()))
            throw new ReglaNegocioException("El cargo seleccionado no existe");

        Usuario u = (idUsuario != null
                ? usuarios.findById(idUsuario).filter(Usuario::isActivo)
                : usuarios.findFirstByRolAndActivoTrueOrderByIdUsuario(Constantes.ROL_RESPONSABLE))
                .orElseThrow(() -> new ReglaNegocioException("No hay un responsable del fondo registrado"));

        
        for (ActualizacionDatos prev : actualizaciones
                .findByEmpleado_IdEmpleadoAndEstado(idEmpleado, Constantes.ACT_PENDIENTE)) {
            cancelarInterno(prev);
        }

        ActualizacionDatos a = new ActualizacionDatos();
        a.setEmpleado(e);
        a.setUsuario(u);
        a.setDatosNuevos(aMapa(r));
        a.setEstado(Constantes.ACT_PENDIENTE);
        a.setFechaSolicitud(LocalDateTime.now(clock));
        actualizaciones.save(a);

        OtpEnviado o = otp.generar(Constantes.DOC_ACTUALIZACION, a.getIdActualizacion(),
                Constantes.EMPLEADO, e.nombreCompleto(), e.getCelular());
        return respuesta(a, "Cambio pendiente de firma. Se envió un código por WhatsApp al celular del empleado",
                o.codigoSimulado());
    }

    //Valida y confirma la actualizacion de datos
    @Transactional(noRollbackFor = ReglaNegocioException.class)
    public ActualizacionResponse firmar(Integer id, String codigo) {
        ActualizacionDatos a = buscar(id);
        if (!Constantes.ACT_PENDIENTE.equals(a.getEstado()))
            throw new ReglaNegocioException("Esta actualización ya no está pendiente de firma (estado: "
                    + a.getEstado() + ")");

        EmpleadoRequest r = aRequest(a.getDatosNuevos());
        Empleado e = a.getEmpleado();

       

        otp.validar(Constantes.DOC_ACTUALIZACION, id, Constantes.EMPLEADO, codigo);   

        empleadoService.aplicar(e, r);                    
        empleados.save(e);
        a.setEstado(Constantes.ACT_FIRMADA);
        a.setFechaAplicacion(LocalDateTime.now(clock));
        actualizaciones.save(a);
        return respuesta(a, "Firma registrada. Los datos del empleado fueron actualizados", null);
    }

    //Reenviar de codigo si es necesario
    @Transactional
    public ActualizacionResponse reenviarCodigo(Integer id) {
        ActualizacionDatos a = buscar(id);
        if (!Constantes.ACT_PENDIENTE.equals(a.getEstado()))
            throw new ReglaNegocioException("Esta actualización ya no está pendiente de firma");
        Empleado e = a.getEmpleado();
        OtpEnviado o = otp.generar(Constantes.DOC_ACTUALIZACION, id, Constantes.EMPLEADO,
                e.nombreCompleto(), e.getCelular());
        return respuesta(a, "Se envió un nuevo código por WhatsApp", o.codigoSimulado());
    }

    //Cancelacion de la actualizacion cuando aun no esta firmada 
    @Transactional
    public ActualizacionResponse cancelar(Integer id) {
        ActualizacionDatos a = buscar(id);
        if (!Constantes.ACT_PENDIENTE.equals(a.getEstado()))
            throw new ReglaNegocioException("Solo se puede cancelar una actualización pendiente de firma");
        cancelarInterno(a);
        return respuesta(a, "Actualización cancelada", null);
    }
    
    //Obtene una actualizacion por id
    @Transactional(readOnly = true)
    public ActualizacionResponse obtener(Integer id) {
        return respuesta(buscar(id), null, null);
    }

    //Lista por empleado las solicitudes de actualizacion de datos
    @Transactional(readOnly = true)
    public List<ActualizacionResponse> listarPorEmpleado(Integer idEmpleado) {
        return actualizaciones.findByEmpleado_IdEmpleadoOrderByIdActualizacionDesc(idEmpleado)
                .stream().map(a -> respuesta(a, null, null)).toList();
    }

    //Borrado logico 
    private void cancelarInterno(ActualizacionDatos a) {
        a.setEstado(Constantes.ACT_CANCELADA);                
        actualizaciones.save(a);
        otp.invalidarPendientes(Constantes.DOC_ACTUALIZACION, a.getIdActualizacion(), Constantes.EMPLEADO);
    }

    //Busca una actualizacion 
    private ActualizacionDatos buscar(Integer id) {
        return actualizaciones.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("La actualización no existe"));
    }

    
    private ActualizacionResponse respuesta(ActualizacionDatos a, String mensaje, String codigoSimulado) {
        return new ActualizacionResponse(a.getIdActualizacion(), a.getEmpleado().getIdEmpleado(), a.getEstado(),
                a.getDatosNuevos(), a.getFechaSolicitud(), a.getFechaAplicacion(), mensaje, codigoSimulado);
    }

    private Map<String, String> aMapa(EmpleadoRequest r) {
        Map<String, String> m = new LinkedHashMap<>();
        m.put("documento", r.documento().trim());
        m.put("nombres", r.nombres().trim());
        m.put("apellidos", r.apellidos().trim());
        m.put("celular", r.celular().trim());
        m.put("correo", r.correo() == null ? "" : r.correo().trim());
        m.put("direccion", r.direccion() == null ? "" : r.direccion().trim());
        m.put("fechaNacimiento", r.fechaNacimiento().toString());
        m.put("cargoId", String.valueOf(r.cargoId()));
        m.put("salario", r.salario().toPlainString());
        return m;
    }

    private EmpleadoRequest aRequest(Map<String, String> m) {
        return new EmpleadoRequest(m.get("documento"), m.get("nombres"), m.get("apellidos"), m.get("celular"),
                m.get("correo"), m.get("direccion"), LocalDate.parse(m.get("fechaNacimiento")),
                Integer.valueOf(m.get("cargoId")), new BigDecimal(m.get("salario")));
    }
}