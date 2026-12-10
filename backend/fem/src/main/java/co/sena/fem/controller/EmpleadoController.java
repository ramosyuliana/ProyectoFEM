package co.sena.fem.controller;

import co.sena.fem.dto.EmpleadoRequest;
import co.sena.fem.model.Empleado;
import co.sena.fem.service.ActualizacionService;
import co.sena.fem.service.EmpleadoService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/empleados")
public class EmpleadoController {

    private final EmpleadoService servicio;
    private final ActualizacionService actualizaciones;

    public EmpleadoController(EmpleadoService servicio, ActualizacionService actualizaciones) {
        this.servicio = servicio;
        this.actualizaciones = actualizaciones;
    }
    
    @Value("${fem.empleado.edicion-directa:false}")
    private boolean edicionDirecta;

    @GetMapping
    public List<Empleado> listar(@RequestParam(required = false) String q) { return servicio.listar(q); }

    @GetMapping("/{id}")
    public Empleado obtener(@PathVariable Integer id) { return servicio.obtener(id); }

    @PostMapping
    public ResponseEntity<Empleado> crear(@Valid @RequestBody EmpleadoRequest r) {
        return ResponseEntity.status(201).body(servicio.crear(r));
    }

 
    @PutMapping("/{id}")
    public ResponseEntity<Object> editar(@PathVariable Integer id, @Valid @RequestBody EmpleadoRequest r,
                                         @RequestParam(required = false) Integer idUsuario) {
        if (edicionDirecta) return ResponseEntity.ok(servicio.editar(id, r));
        return ResponseEntity.accepted().body(actualizaciones.solicitar(id, r, idUsuario));
    }

   
    @PatchMapping("/{id}/inactivar")
    public ResponseEntity<Void> inactivar(@PathVariable Integer id) {
        servicio.inactivar(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/activar")
    public ResponseEntity<Void> activar(@PathVariable Integer id) {
        servicio.activar(id);
        return ResponseEntity.noContent().build();
    }
}
