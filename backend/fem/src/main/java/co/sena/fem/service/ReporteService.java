package co.sena.fem.service;

import co.sena.fem.dto.*;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.*;
import co.sena.fem.repository.*;
import co.sena.fem.util.Constantes;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


@Service
@Transactional(readOnly = true)
public class ReporteService {

    private final DescuentoNominaRepository descuentos;
    private final PrestamoRepository prestamos;
    private final TipoPrestamoRepository tipos;
    private final EmpleadoRepository empleados;
    private final AfiliacionRepository afiliaciones;

    public ReporteService(DescuentoNominaRepository descuentos, PrestamoRepository prestamos, TipoPrestamoRepository tipos, EmpleadoRepository empleados, AfiliacionRepository afiliaciones) {
        this.descuentos = descuentos;
        this.prestamos = prestamos;
        this.tipos = tipos;
        this.empleados = empleados;
        this.afiliaciones = afiliaciones;
    }
    
    

    //Descuentos por empleado y total recaudado del período. 
    public ReporteDescuentos descuentosPorPeriodo(String periodo) {
        if (periodo == null || !periodo.matches(Constantes.REGEX_PERIODO))
            throw new ReglaNegocioException("El período debe tener el formato AAAA-MM (ejemplo: 2026-12)");

        Map<Integer, BigDecimal[]> acumulado = new LinkedHashMap<>();   // [aporte, cuotas]
        Map<Integer, String> nombres = new HashMap<>();
        for (DescuentoNomina d : descuentos.findByPeriodoOrderByEmpleado_ApellidosAscIdDescuentoAsc(periodo)) {
            Integer id = d.getEmpleado().getIdEmpleado();
            nombres.put(id, d.getEmpleado().nombreCompleto());
            BigDecimal[] v = acumulado.computeIfAbsent(id, k -> new BigDecimal[] {BigDecimal.ZERO, BigDecimal.ZERO});
            if (Constantes.CONCEPTO_APORTE.equals(d.getConcepto())) v[0] = v[0].add(d.getValor());
            else v[1] = v[1].add(d.getValor());
        }
        List<ReporteDescuentos.Linea> lineas = new ArrayList<>();
        BigDecimal total = BigDecimal.ZERO;
        for (Map.Entry<Integer, BigDecimal[]> en : acumulado.entrySet()) {
            BigDecimal suma = en.getValue()[0].add(en.getValue()[1]);
            lineas.add(new ReporteDescuentos.Linea(en.getKey(), nombres.get(en.getKey()),
                    en.getValue()[0], en.getValue()[1], suma));
            total = total.add(suma);
        }
        return new ReporteDescuentos(periodo, lineas, total);
    }

    //Préstamos por tipo y estado. 
    public List<ResumenPrestamos> prestamosPorTipoEstado() {
        Map<String, long[]> cant = new TreeMap<>();
        Map<String, BigDecimal> monto = new HashMap<>();
        for (Prestamo p : prestamos.findAll()) {
            String clave = p.getTipo().getNombre() + "|" + p.getEstado();
            cant.computeIfAbsent(clave, k -> new long[1])[0]++;
            monto.merge(clave, p.getMonto(), BigDecimal::add);
        }
        List<ResumenPrestamos> r = new ArrayList<>();
        for (Map.Entry<String, long[]> e : cant.entrySet()) {
            String[] partes = e.getKey().split("\\|");
            r.add(new ResumenPrestamos(partes[0], partes[1], e.getValue()[0], monto.get(e.getKey())));
        }
        return r;
    }

    //Empleados con el total de sus cuotas y el porcentaje que representan de su salario. 
    public List<EndeudamientoEmpleado> endeudamiento() {
        List<EndeudamientoEmpleado> r = new ArrayList<>();
        for (Empleado e : empleados.findByActivoTrueOrderByApellidosAscNombresAsc()) {
            BigDecimal cuotas = prestamos.sumaCuotas(e.getIdEmpleado(), Constantes.VIGENTES);
            BigDecimal aporte = afiliaciones.findByEmpleado_IdEmpleado(e.getIdEmpleado())
                    .map(Afiliacion::getAporteMensual).orElse(BigDecimal.ZERO);
            r.add(new EndeudamientoEmpleado(e.getIdEmpleado(), e.nombreCompleto(), e.getSalario(), cuotas,
                    pct(cuotas, e.getSalario()), aporte, pct(cuotas.add(aporte), e.getSalario())));
        }
        return r;
    }

    //Total recaudado por tipo de préstamo. 
    public List<RecaudadoTipo> recaudadoPorTipo() {
        Map<String, long[]> n = new LinkedHashMap<>();
        Map<String, BigDecimal> suma = new HashMap<>();
        for (TipoPrestamo t : tipos.findAll()) {
            n.put(t.getNombre(), new long[1]);
            suma.put(t.getNombre(), BigDecimal.ZERO);
        }
        for (DescuentoNomina d : descuentos.findByConceptoAndPrestamoIsNotNull(Constantes.CONCEPTO_CUOTA)) {
            String tipo = d.getPrestamo().getTipo().getNombre();
            n.computeIfAbsent(tipo, k -> new long[1])[0]++;
            suma.merge(tipo, d.getValor(), BigDecimal::add);
        }
        List<RecaudadoTipo> r = new ArrayList<>();
        n.forEach((tipo, c) -> r.add(new RecaudadoTipo(tipo, c[0], suma.get(tipo))));
        r.sort(Comparator.comparing(RecaudadoTipo::totalRecaudado).reversed());
        return r;
    }

    private BigDecimal pct(BigDecimal parte, BigDecimal salario) {
        if (salario.signum() == 0) return BigDecimal.ZERO;
        return parte.multiply(BigDecimal.valueOf(100)).divide(salario, 2, RoundingMode.HALF_UP);
    }
}