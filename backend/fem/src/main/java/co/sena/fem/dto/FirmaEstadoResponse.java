package co.sena.fem.dto;

import java.time.LocalDateTime;

public record FirmaEstadoResponse(Integer idPrestamo, String estadoPrestamo, FirmaInfo empleado, FirmaInfo gerente,
                                  String mensaje, String codigoSimulado) {
    /** estado: sin_solicitar | pendiente | firmado | vencido */
    public record FirmaInfo(String nombre, String estado, LocalDateTime enviadoEl, LocalDateTime firmadoEl) { }
}