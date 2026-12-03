package co.sena.fem.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@Entity @Table(name = "afiliacion")
public class Afiliacion {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idAfiliacion;

    @OneToOne(optional = false)
    @JoinColumn(name = "id_empleado", unique = true)
    private Empleado empleado;

    private LocalDate fechaAfiliacion;
    private BigDecimal aporteMensual;
    private BigDecimal saldoAhorro = BigDecimal.ZERO;

    public Integer getIdAfiliacion() {
        return idAfiliacion;
    }

    public void setIdAfiliacion(Integer idAfiliacion) {
        this.idAfiliacion = idAfiliacion;
    }

    public Empleado getEmpleado() {
        return empleado;
    }

    public void setEmpleado(Empleado empleado) {
        this.empleado = empleado;
    }

    public LocalDate getFechaAfiliacion() {
        return fechaAfiliacion;
    }

    public void setFechaAfiliacion(LocalDate fechaAfiliacion) {
        this.fechaAfiliacion = fechaAfiliacion;
    }

    public BigDecimal getAporteMensual() {
        return aporteMensual;
    }

    public void setAporteMensual(BigDecimal aporteMensual) {
        this.aporteMensual = aporteMensual;
    }

    public BigDecimal getSaldoAhorro() {
        return saldoAhorro;
    }

    public void setSaldoAhorro(BigDecimal saldoAhorro) {
        this.saldoAhorro = saldoAhorro;
    }
    
    
}