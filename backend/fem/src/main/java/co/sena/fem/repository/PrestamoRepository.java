package co.sena.fem.repository;

import co.sena.fem.model.Prestamo;
import java.math.BigDecimal;
import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface PrestamoRepository extends JpaRepository<Prestamo, Integer> {

    @Query("""
           select p from Prestamo p
           where (:estado is null or p.estado = :estado)
             and (:empleadoId is null or p.empleado.idEmpleado = :empleadoId)
           order by p.idPrestamo desc
           """)
    List<Prestamo> filtrar(@Param("estado") String estado, @Param("empleadoId") Integer empleadoId);

    /** Suma de cuotas de los préstamos del empleado en los estados dados (RN-05). */
    @Query("""
           select coalesce(sum(p.cuotaMensual), 0) from Prestamo p
           where p.empleado.idEmpleado = :id and p.estado in :estados
           """)
    BigDecimal sumaCuotas(@Param("id") Integer idEmpleado, @Param("estados") Collection<String> estados);

    List<Prestamo> findByEmpleado_IdEmpleadoAndEstadoInOrderByIdPrestamo(Integer idEmpleado, Collection<String> estados);

    List<Prestamo> findByEmpleado_IdEmpleadoAndEstadoInAndDescuentaNominaTrueOrderByIdPrestamo(
            Integer idEmpleado, Collection<String> estados);
}