package co.sena.fem.service;

import co.sena.fem.dto.EmpleadoRequest;
import co.sena.fem.exception.RecursoNoEncontradoException;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Cargo;
import co.sena.fem.model.Empleado;
import co.sena.fem.repository.*;
import java.util.List;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;



@Service
public class EmpleadoService {

    private final EmpleadoRepository empleados;
    private final CargoRepository cargos;

    public EmpleadoService(EmpleadoRepository empleados, CargoRepository cargos) {
        this.empleados = empleados;
        this.cargos = cargos;
    }
    
    @Transactional(readOnly = true)
    public List<Empleado> listar(String q) {
        if (q == null || q.isBlank()) {
            return empleados.findAll(Sort.by("apellidos", "nombres"));
        }
        return empleados.buscar(q.trim());
    }

    @Transactional(readOnly = true)
    public Empleado obtener(Integer id) {
        return empleados.findById(id)
                .orElseThrow(() -> new RecursoNoEncontradoException("El empleado no existe"));
    }

    /** RF-01 + RN-01. */
    @Transactional
    public Empleado crear(EmpleadoRequest r) {
        if (empleados.existsByDocumento(r.documento().trim()))
            throw new ReglaNegocioException("El documento ya está registrado");
        // También con indicativo: hay registros antiguos guardados como 57XXXXXXXXXX.
        if (empleados.existsByCelular(r.celular()) || empleados.existsByCelular("57" + r.celular()))
            throw new ReglaNegocioException("El celular ya está registrado");
        return empleados.save(aplicar(new Empleado(), r));
    }

    /** Edición directa. Solo se usa si fem.empleado.edicion-directa=true (ver RN-07 en ActualizacionService). */
    @Transactional
    public Empleado editar(Integer id, EmpleadoRequest r) {
        Empleado e = obtener(id);
        return empleados.save(aplicar(e, r));
    }

    /** RF-04: borrado lógico. */
    @Transactional
    public void inactivar(Integer id) {
        Empleado e = obtener(id);
        e.setActivo(false);
        empleados.save(e);
    }

    /** Reactiva un empleado inactivado (deshace el borrado lógico). */
    @Transactional
    public void activar(Integer id) {
        Empleado e = obtener(id);
        if (e.isActivo())
            throw new ReglaNegocioException("El empleado ya está activo");
        e.setActivo(true);
        empleados.save(e);
    }


    public Empleado aplicar(Empleado e, EmpleadoRequest r) {
        Cargo cargo = cargos.findById(r.cargoId())
                .orElseThrow(() -> new ReglaNegocioException("El cargo seleccionado no existe"));
        e.setDocumento(r.documento().trim());
        e.setNombres(r.nombres().trim());
        e.setApellidos(r.apellidos().trim());
        e.setCelular(r.celular().trim());
        e.setCorreo(r.correo() == null || r.correo().isBlank() ? null : r.correo().trim());
        e.setDireccion(r.direccion() == null || r.direccion().isBlank() ? null : r.direccion().trim());
        e.setFechaNacimiento(r.fechaNacimiento());
        e.setCargo(cargo);
        e.setSalario(r.salario());
        return e;
    }
}