package co.sena.fem.model;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;


@Entity @Table(name = "descuento_nomina")
public class DescuentoNomina {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idDescuento;

    @ManyToOne(optional = false)
    @JoinColumn(name = "id_empleado")
    private Empleado empleado;

    @ManyToOne
    @JoinColumn(name = "id_prestamo")      
    private Prestamo prestamo;

    @ManyToOne
    @JoinColumn(name = "id_plan")
    private PlanPago plan;

    private String periodo;
    private String concepto;
    private BigDecimal valor;
    private LocalDateTime fechaGeneracion;

    public Integer getIdDescuento() {
        return idDescuento;
    }

    public void setIdDescuento(Integer idDescuento) {
        this.idDescuento = idDescuento;
    }

    public Empleado getEmpleado() {
        return empleado;
    }

    public void setEmpleado(Empleado empleado) {
        this.empleado = empleado;
    }

    public Prestamo getPrestamo() {
        return prestamo;
    }

    public void setPrestamo(Prestamo prestamo) {
        this.prestamo = prestamo;
    }

    public PlanPago getPlan() {
        return plan;
    }

    public void setPlan(PlanPago plan) {
        this.plan = plan;
    }

    public String getPeriodo() {
        return periodo;
    }

    public void setPeriodo(String periodo) {
        this.periodo = periodo;
    }

    public String getConcepto() {
        return concepto;
    }

    public void setConcepto(String concepto) {
        this.concepto = concepto;
    }

    public BigDecimal getValor() {
        return valor;
    }

    public void setValor(BigDecimal valor) {
        this.valor = valor;
    }

    public LocalDateTime getFechaGeneracion() {
        return fechaGeneracion;
    }

    public void setFechaGeneracion(LocalDateTime fechaGeneracion) {
        this.fechaGeneracion = fechaGeneracion;
    }
    
    
}