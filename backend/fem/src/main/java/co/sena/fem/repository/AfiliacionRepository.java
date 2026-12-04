package co.sena.fem.repository;

import co.sena.fem.model.Afiliacion;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AfiliacionRepository extends JpaRepository<Afiliacion, Integer> {
    Optional<Afiliacion> findByEmpleado_IdEmpleado(Integer idEmpleado);
    boolean existsByEmpleado_IdEmpleado(Integer idEmpleado);
}