package co.sena.fem.dto;

import java.math.BigDecimal;
import java.util.List;

public record ReporteDescuentos(String periodo, List<Linea> empleados, BigDecimal totalRecaudado) {
    public record Linea(Integer idEmpleado, String empleado, BigDecimal aporte, BigDecimal cuotas, BigDecimal total) { }
}