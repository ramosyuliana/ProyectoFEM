package co.sena.fem.model;

import jakarta.persistence.*;
import java.math.BigDecimal;


@Entity @Table(name = "tipo_prestamo")
public class TipoPrestamo {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idTipo;
    private String nombre;
    private BigDecimal montoMax;
    private Integer plazoMax;
    private BigDecimal tasa;          

    public Integer getIdTipo() {
        return idTipo;
    }

    public void setIdTipo(Integer idTipo) {
        this.idTipo = idTipo;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public BigDecimal getMontoMax() {
        return montoMax;
    }

    public void setMontoMax(BigDecimal montoMax) {
        this.montoMax = montoMax;
    }

    public Integer getPlazoMax() {
        return plazoMax;
    }

    public void setPlazoMax(Integer plazoMax) {
        this.plazoMax = plazoMax;
    }

    public BigDecimal getTasa() {
        return tasa;
    }

    public void setTasa(BigDecimal tasa) {
        this.tasa = tasa;
    }

    


}