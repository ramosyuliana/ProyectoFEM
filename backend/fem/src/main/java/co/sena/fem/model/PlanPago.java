package co.sena.fem.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDate;


@Entity @Table(name = "plan_pago")
public class PlanPago {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idPlan;

    @JsonIgnore
    @ManyToOne(optional = false)
    @JoinColumn(name = "id_prestamo")
    private Prestamo prestamo;

    private Integer numero;
    private LocalDate fechaVencimiento;
    private BigDecimal valorCuota;
    private BigDecimal interes;
    private BigDecimal abonoCapital;
    private BigDecimal saldo;
    private String estado;

    public Integer getIdPlan() {
        return idPlan;
    }

    public void setIdPlan(Integer idPlan) {
        this.idPlan = idPlan;
    }

    public Prestamo getPrestamo() {
        return prestamo;
    }

    public void setPrestamo(Prestamo prestamo) {
        this.prestamo = prestamo;
    }

    public Integer getNumero() {
        return numero;
    }

    public void setNumero(Integer numero) {
        this.numero = numero;
    }

    public LocalDate getFechaVencimiento() {
        return fechaVencimiento;
    }

    public void setFechaVencimiento(LocalDate fechaVencimiento) {
        this.fechaVencimiento = fechaVencimiento;
    }

    public BigDecimal getValorCuota() {
        return valorCuota;
    }

    public void setValorCuota(BigDecimal valorCuota) {
        this.valorCuota = valorCuota;
    }

    public BigDecimal getInteres() {
        return interes;
    }

    public void setInteres(BigDecimal interes) {
        this.interes = interes;
    }

    public BigDecimal getAbonoCapital() {
        return abonoCapital;
    }

    public void setAbonoCapital(BigDecimal abonoCapital) {
        this.abonoCapital = abonoCapital;
    }

    public BigDecimal getSaldo() {
        return saldo;
    }

    public void setSaldo(BigDecimal saldo) {
        this.saldo = saldo;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }
    
    
}