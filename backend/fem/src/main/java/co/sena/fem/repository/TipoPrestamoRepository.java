package co.sena.fem.repository;

import co.sena.fem.model.TipoPrestamo;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TipoPrestamoRepository extends JpaRepository<TipoPrestamo, Integer> {
    boolean existsByNombre(String nombre);
    boolean existsByNombreAndIdTipoNot(String nombre, Integer id);
}