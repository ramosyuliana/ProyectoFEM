package co.sena.fem.controller;

import co.sena.fem.dto.*;
import co.sena.fem.service.ReporteService;
import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/reportes")
public class ReporteController {
    private final ReporteService servicio;

    public ReporteController(ReporteService servicio) {
        this.servicio = servicio;
    }
    
    
    //Reporte de descuentos por empleado y total recaudado en el período.
    @GetMapping("/descuentos")
    public ReporteDescuentos descuentos(@RequestParam String periodo) { return servicio.descuentosPorPeriodo(periodo); }

    //Reporte de préstamos por tipo y estado (solicitado, aprobado, en pago, pagado).
    @GetMapping("/prestamos-por-tipo-estado")
    public List<ResumenPrestamos> prestamos() { return servicio.prestamosPorTipoEstado(); }

    @GetMapping("/endeudamiento")
    public List<EndeudamientoEmpleado> endeudamiento() { return servicio.endeudamiento(); }

    @GetMapping("/recaudado-por-tipo")
    public List<RecaudadoTipo> recaudado() { return servicio.recaudadoPorTipo(); }
}
