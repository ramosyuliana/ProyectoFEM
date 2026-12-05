package co.sena.fem.controller;

import co.sena.fem.dto.NominaResultado;
import co.sena.fem.service.NominaService;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** RF-21 */
@RestController
@RequestMapping("/api/nomina")
public class NominaController {
    private final NominaService servicio;

    public NominaController(NominaService servicio) {
        this.servicio = servicio;
    }
    

    @PostMapping("/{periodo}")
    public ResponseEntity<NominaResultado> generar(@PathVariable String periodo) {
        return ResponseEntity.status(201).body(servicio.generar(periodo));
    }

    @GetMapping("/periodos")
    public List<String> periodos() { return servicio.periodos(); }
}
