package co.sena.fem.repository;

import co.sena.fem.model.ActualizacionDatos;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ActualizacionDatosRepository extends JpaRepository<ActualizacionDatos, Integer> {
    List<ActualizacionDatos> findByEmpleado_IdEmpleadoOrderByIdActualizacionDesc(Integer idEmpleado);
    List<ActualizacionDatos> findByEmpleado_IdEmpleadoAndEstado(Integer idEmpleado, String estado);
}