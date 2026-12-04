package co.sena.fem.repository;

import co.sena.fem.model.Aporte;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AporteRepository extends JpaRepository<Aporte, Integer> {
    boolean existsByAfiliacion_IdAfiliacionAndPeriodo(Integer idAfiliacion, String periodo);
    List<Aporte> findByAfiliacion_IdAfiliacionOrderByPeriodoDesc(Integer idAfiliacion);
}