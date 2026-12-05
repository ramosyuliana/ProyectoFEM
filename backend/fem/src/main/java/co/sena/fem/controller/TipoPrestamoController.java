package co.sena.fem.controller;

import co.sena.fem.dto.TipoPrestamoRequest;
import co.sena.fem.model.TipoPrestamo;
import co.sena.fem.service.TipoPrestamoService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** RF-08 */
@RestController
@RequestMapping("/api/tipos-prestamo")
public class TipoPrestamoController {
    private final TipoPrestamoService servicio;

    public TipoPrestamoController(TipoPrestamoService servicio) {
        this.servicio = servicio;
    }
 

    @GetMapping
    public List<TipoPrestamo> listar() { return servicio.listar(); }

    @PostMapping
    public ResponseEntity<TipoPrestamo> crear(@Valid @RequestBody TipoPrestamoRequest r) {
        return ResponseEntity.status(201).body(servicio.crear(r));
    }

    @PutMapping("/{id}")
    public TipoPrestamo editar(@PathVariable Integer id, @Valid @RequestBody TipoPrestamoRequest r) {
        return servicio.editar(id, r);
    }
}
