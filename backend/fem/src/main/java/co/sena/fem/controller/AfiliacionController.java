package co.sena.fem.controller;

import co.sena.fem.dto.AfiliacionRequest;
import co.sena.fem.dto.CambioAporteRequest;
import co.sena.fem.dto.EstadoCuentaResponse;
import co.sena.fem.model.Afiliacion;
import co.sena.fem.service.AfiliacionService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/afiliaciones")
public class AfiliacionController {
    private final AfiliacionService servicio;

    public AfiliacionController(AfiliacionService servicio) {
        this.servicio = servicio;
    }

    
    @PostMapping
    public ResponseEntity<Afiliacion> afiliar(@Valid @RequestBody AfiliacionRequest r) {
        return ResponseEntity.status(201).body(servicio.afiliar(r));
    }

    @GetMapping
    public List<Afiliacion> listar() { return servicio.listar(); }

    @GetMapping("/empleado/{idEmpleado}")
    public Afiliacion obtener(@PathVariable Integer idEmpleado) { return servicio.obtenerPorEmpleado(idEmpleado); }

    @PutMapping("/empleado/{idEmpleado}/aporte-mensual")
    public Afiliacion cambiarAporte(@PathVariable Integer idEmpleado, @Valid @RequestBody CambioAporteRequest r) {
        return servicio.cambiarAporte(idEmpleado, r.aporteMensual());
    }

    //Consultar el estado de cuenta del afiliado
    @GetMapping("/empleado/{idEmpleado}/estado-cuenta")
    public EstadoCuentaResponse estadoCuenta(@PathVariable Integer idEmpleado) {
        return servicio.estadoCuenta(idEmpleado);
    }
}
