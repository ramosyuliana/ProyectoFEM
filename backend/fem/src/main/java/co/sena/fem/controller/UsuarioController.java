package co.sena.fem.controller;

import co.sena.fem.model.Usuario;
import co.sena.fem.repository.UsuarioRepository;
import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/usuarios")
public class UsuarioController {
    private final UsuarioRepository usuarios;

    public UsuarioController(UsuarioRepository usuarios) {
        this.usuarios = usuarios;
    }


    @GetMapping
    public List<Usuario> listar(@RequestParam(required = false) String rol) {
        return rol == null || rol.isBlank() ? usuarios.findByActivoTrueOrderByNombre()
                : usuarios.findByRolAndActivoTrueOrderByNombre(rol);
    }
}
