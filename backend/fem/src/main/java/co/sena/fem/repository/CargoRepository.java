package co.sena.fem.repository;


import co.sena.fem.model.Cargo;
import org.springframework.data.jpa.repository.JpaRepository;


public interface CargoRepository extends JpaRepository<Cargo, Integer>{
    boolean existsByNombre(String nombre);
    
}
