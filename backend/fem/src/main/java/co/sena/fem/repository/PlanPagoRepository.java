package co.sena.fem.repository;

import co.sena.fem.model.PlanPago;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PlanPagoRepository extends JpaRepository<PlanPago, Integer> {
    List<PlanPago> findByPrestamo_IdPrestamoOrderByNumero(Integer idPrestamo);
    long countByPrestamo_IdPrestamoAndEstado(Integer idPrestamo, String estado);

    /** Siguiente cuota pendiente cuyo vencimiento ya cae en el período (o antes). */
    Optional<PlanPago> findFirstByPrestamo_IdPrestamoAndEstadoAndFechaVencimientoLessThanEqualOrderByNumero(
            Integer idPrestamo, String estado, LocalDate hasta);
}