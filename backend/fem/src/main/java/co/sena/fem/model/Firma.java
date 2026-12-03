package co.sena.fem.model;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import java.time.LocalDateTime;


@Entity @Table(name = "firma")
public class Firma {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer idFirma;

    private String docTipo;
    private Integer referenciaId;
    private String firmante;
    private String nombreFirmante;
    private String celularDestino;

    @JsonIgnore                         
    private String codigoOtp;

    private LocalDateTime enviadoEl;
    private LocalDateTime firmadoEl;
    private String estado;
    private Integer intentosFallidos = 0;

    public Integer getIdFirma() {
        return idFirma;
    }

    public void setIdFirma(Integer idFirma) {
        this.idFirma = idFirma;
    }

    public String getDocTipo() {
        return docTipo;
    }

    public void setDocTipo(String docTipo) {
        this.docTipo = docTipo;
    }

    public Integer getReferenciaId() {
        return referenciaId;
    }

    public void setReferenciaId(Integer referenciaId) {
        this.referenciaId = referenciaId;
    }

    public String getFirmante() {
        return firmante;
    }

    public void setFirmante(String firmante) {
        this.firmante = firmante;
    }

    public String getNombreFirmante() {
        return nombreFirmante;
    }

    public void setNombreFirmante(String nombreFirmante) {
        this.nombreFirmante = nombreFirmante;
    }

    public String getCelularDestino() {
        return celularDestino;
    }

    public void setCelularDestino(String celularDestino) {
        this.celularDestino = celularDestino;
    }

    public String getCodigoOtp() {
        return codigoOtp;
    }

    public void setCodigoOtp(String codigoOtp) {
        this.codigoOtp = codigoOtp;
    }

    public LocalDateTime getEnviadoEl() {
        return enviadoEl;
    }

    public void setEnviadoEl(LocalDateTime enviadoEl) {
        this.enviadoEl = enviadoEl;
    }

    public LocalDateTime getFirmadoEl() {
        return firmadoEl;
    }

    public void setFirmadoEl(LocalDateTime firmadoEl) {
        this.firmadoEl = firmadoEl;
    }

    public String getEstado() {
        return estado;
    }

    public void setEstado(String estado) {
        this.estado = estado;
    }

    public Integer getIntentosFallidos() {
        return intentosFallidos;
    }

    public void setIntentosFallidos(Integer intentosFallidos) {
        this.intentosFallidos = intentosFallidos;
    }
    
    
}