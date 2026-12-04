package co.sena.fem.service;

import co.sena.fem.dto.Capacidad;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Empleado;
import co.sena.fem.repository.PrestamoRepository;
import co.sena.fem.util.Constantes;
import co.sena.fem.util.Formato;
import java.math.BigDecimal;
import java.math.RoundingMode;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

//Aporte mensual + cuotas de TODOS los préstamos vigentes no pueden superar el 50 % del salario.
@Service
public class CapacidadService {

    private final PrestamoRepository prestamos;

    public CapacidadService(PrestamoRepository prestamos) {
        this.prestamos = prestamos;
    }
    
    
    
    @Value("${fem.endeudamiento.porcentaje-max:50}")
    private BigDecimal porcentajeMax;

    public Capacidad calcular(Empleado e, BigDecimal aporteMensual, BigDecimal cuotaNueva) {
        BigDecimal vigentes = prestamos.sumaCuotas(e.getIdEmpleado(), Constantes.VIGENTES);
        BigDecimal limite = e.getSalario().multiply(porcentajeMax)
                .divide(BigDecimal.valueOf(100), 2, RoundingMode.HALF_UP);
        BigDecimal total = aporteMensual.add(vigentes).add(cuotaNueva);
        return new Capacidad(e.getSalario(), limite, aporteMensual, vigentes, cuotaNueva, total,
                total.compareTo(limite) <= 0);
    }

    public void validar(Empleado e, BigDecimal aporteMensual, BigDecimal cuotaNueva) {
        Capacidad c = calcular(e, aporteMensual, cuotaNueva);
        if (!c.cumple()) {
            throw new ReglaNegocioException(
                "Supera la capacidad de endeudamiento: el aporte mensual más las cuotas de todos los préstamos ("
                + Formato.formato(c.totalComprometido()) + ") no puede superar el "
                + porcentajeMax.stripTrailingZeros().toPlainString() + " % del salario ("
                + Formato.formato(c.limite()) + ")");
        }
    }
}