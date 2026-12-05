package co.sena.fem.controller;

import co.sena.fem.dto.ActualizacionResponse;
import co.sena.fem.dto.CodigoRequest;
import co.sena.fem.service.ActualizacionService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.web.bind.annotation.*;


@RestController
@RequestMapping("/api")
public class ActualizacionController {
    private final ActualizacionService servicio;

    public ActualizacionController(ActualizacionService servicio) {
        this.servicio = servicio;
    }

    
    @GetMapping("/actualizaciones/{id}")
    public ActualizacionResponse obtener(@PathVariable Integer id) { return servicio.obtener(id); }

    
    @GetMapping("/empleados/{idEmpleado}/actualizaciones")
    public List<ActualizacionResponse> porEmpleado(@PathVariable Integer idEmpleado) {
        return servicio.listarPorEmpleado(idEmpleado);
    }

    //El empleado ingresa el código; solo entonces el cambio queda aplicado.
    @PostMapping("/actualizaciones/{id}/firmar")
    public ActualizacionResponse firmar(@PathVariable Integer id, @Valid @RequestBody CodigoRequest r) {
        return servicio.firmar(id, r.codigo());
    }

    @PostMapping("/actualizaciones/{id}/reenviar-codigo")
    public ActualizacionResponse reenviar(@PathVariable Integer id) { return servicio.reenviarCodigo(id); }

    @PatchMapping("/actualizaciones/{id}/cancelar")
    public ActualizacionResponse cancelar(@PathVariable Integer id) { return servicio.cancelar(id); }
}
