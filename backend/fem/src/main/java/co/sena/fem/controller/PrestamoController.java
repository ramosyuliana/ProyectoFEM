package co.sena.fem.controller;

import co.sena.fem.dto.DescuentoNominaRequest;
import co.sena.fem.dto.PrestamoRequest;
import co.sena.fem.dto.SimulacionResponse;
import co.sena.fem.model.PlanPago;
import co.sena.fem.model.Prestamo;
import co.sena.fem.service.PrestamoService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/prestamos")
public class PrestamoController {
    private final PrestamoService servicio;

    public PrestamoController(PrestamoService servicio) {
        this.servicio = servicio;
    }
    


    //Vista previa de la cuota y del plan, sin guardar 
    @PostMapping("/simular")
    public SimulacionResponse simular(@Valid @RequestBody PrestamoRequest r) { return servicio.simular(r); }

    //Solicita un prestamo para un afiliado
    @PostMapping
    public ResponseEntity<Prestamo> solicitar(@Valid @RequestBody PrestamoRequest r) {
        return ResponseEntity.status(201).body(servicio.solicitar(r));
    }

    @GetMapping
    public List<Prestamo> listar(@RequestParam(required = false) String estado,
                                 @RequestParam(required = false) Integer empleadoId) {
        return servicio.listar(estado, empleadoId);
    }

    @GetMapping("/{id}")
    public Prestamo obtener(@PathVariable Integer id) { return servicio.obtener(id); }

    //Generar y mostrar el plan de pagos (tabla de amortización) del préstamo.
    @GetMapping("/{id}/plan-pago")
    public List<PlanPago> planPago(@PathVariable Integer id) { return servicio.planPago(id); }

    //Marcar el préstamo para descuento por nómina (libranza).
    @PatchMapping("/{id}/descuento-nomina")
    public Prestamo descuentoNomina(@PathVariable Integer id, @Valid @RequestBody DescuentoNominaRequest r) {
        return servicio.cambiarDescuentoNomina(id, r.descuentaNomina());
    }
}
