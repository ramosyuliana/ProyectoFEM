package co.sena.fem.controller;

import co.sena.fem.dto.AporteRequest;
import co.sena.fem.model.Aporte;
import co.sena.fem.service.AporteService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/aportes")
public class AporteController {
    private final AporteService servicio;

    public AporteController(AporteService servicio) {
        this.servicio = servicio;
    }

   
    //Registrar los aportes mensuales y actualizar el saldo de ahorro del afiliado.
    @PostMapping
    public ResponseEntity<Aporte> registrar(@Valid @RequestBody AporteRequest r) {
        return ResponseEntity.status(201).body(servicio.registrar(r.idEmpleado(), r.periodo(), r.valor()));
    }

    @GetMapping("/empleado/{idEmpleado}")
    public List<Aporte> historial(@PathVariable Integer idEmpleado) { return servicio.historial(idEmpleado); }
}
