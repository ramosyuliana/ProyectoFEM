package co.sena.fem.controller;

import co.sena.fem.dto.CargoRequest;
import co.sena.fem.model.Cargo;
import co.sena.fem.service.CargoService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/cargos")
public class CargoController {
    private final CargoService servicio;

    public CargoController(CargoService servicio) {
        this.servicio = servicio;
    }

    
   
    @GetMapping
    public List<Cargo> listar() { return servicio.listar(); }

    @PostMapping
    public ResponseEntity<Cargo> crear(@Valid @RequestBody CargoRequest r) {
        return ResponseEntity.status(201).body(servicio.crear(r));
    }

    @PutMapping("/{id}")
    public Cargo editar(@PathVariable Integer id, @Valid @RequestBody CargoRequest r) {
        return servicio.editar(id, r);
    }
}
