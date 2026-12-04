package co.sena.fem.repository;

import co.sena.fem.model.DescuentoNomina;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface DescuentoNominaRepository extends JpaRepository<DescuentoNomina, Integer> {
    boolean existsByPeriodo(String periodo);
    List<DescuentoNomina> findByPeriodoOrderByEmpleado_ApellidosAscIdDescuentoAsc(String periodo);
    List<DescuentoNomina> findByConceptoAndPrestamoIsNotNull(String concepto);

    @Query("select distinct d.periodo from DescuentoNomina d order by d.periodo desc")
    List<String> periodos();
}