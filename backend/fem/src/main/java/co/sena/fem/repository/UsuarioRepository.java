package co.sena.fem.repository;

import co.sena.fem.model.Usuario;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {
    Optional<Usuario> findFirstByRolAndActivoTrueOrderByIdUsuario(String rol);
    List<Usuario> findByActivoTrueOrderByNombre();
    List<Usuario> findByRolAndActivoTrueOrderByNombre(String rol);
}