package co.sena.fem.service;

import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.integration.WhatsAppClient;
import co.sena.fem.model.Firma;
import co.sena.fem.repository.FirmaRepository;
import co.sena.fem.util.Constantes;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Clock;
import java.time.LocalDateTime;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Corazón del taller: generación, envío, vigencia y validación del código de un solo uso.
 * aleatorio (SecureRandom), un solo uso, vence a los 10 minutos.
 *   código incorrecto o vencido no firma; tras 3 intentos fallidos se reenvía uno nuevo.
 */
@Slf4j
@Service
public class OtpService {

    /** codigoSimulado solo se llena en modo simulado (para pruebas y evidencia). */
    public record OtpEnviado(Firma firma, String codigoSimulado) { }

    private final FirmaRepository firmas;
    private final WhatsAppClient whatsapp;
    private final Clock clock;

    public OtpService(FirmaRepository firmas, WhatsAppClient whatsapp, Clock clock) {
        this.firmas = firmas;
        this.whatsapp = whatsapp;
        this.clock = clock;
    }


    

    @Value("${fem.otp.minutos-vigencia:10}")
    private int minutosVigencia;

    @Value("${fem.otp.max-intentos:3}")
    private int maxIntentos;

    private final SecureRandom random = new SecureRandom();

    //Genera un código nuevo, invalida los pendientes anteriores del mismo firmante y lo envía por WhatsApp. 
    //
    // Primero se envía y después se guarda: si WhatsApp falla no se toca la BD y no queda un código
    // huérfano. noRollbackFor evita que ese error marque como "solo rollback" la transacción de quien
    // llama (p. ej. la firma del empleado, que sí debe quedar guardada) y termine en un error 500.
    @Transactional(noRollbackFor = ReglaNegocioException.class)
    public OtpEnviado generar(String docTipo, Integer referenciaId, String firmante, String nombre, String celular) {
        String codigo = String.format("%06d", random.nextInt(1_000_000));
        whatsapp.enviar(celular, "Su codigo FEM es: " + codigo
                + ". Vence en " + minutosVigencia + " minutos. No lo comparta.");

        invalidarPendientes(docTipo, referenciaId, firmante);
        Firma f = new Firma();
        f.setDocTipo(docTipo);
        f.setReferenciaId(referenciaId);
        f.setFirmante(firmante);
        f.setNombreFirmante(nombre);
        f.setCelularDestino(celular);
        f.setCodigoOtp(codigo);
        f.setEnviadoEl(LocalDateTime.now(clock));
        f.setEstado(Constantes.FIRMA_PENDIENTE);
        f.setIntentosFallidos(0);
        firmas.save(f);
        return new OtpEnviado(f, whatsapp.esSimulado() ? codigo : null);
    }

    
    @Transactional
    public void invalidarPendientes(String docTipo, Integer referenciaId, String firmante) {
        for (Firma p : firmas.findByDocTipoAndReferenciaIdAndFirmanteAndEstado(
                docTipo, referenciaId, firmante, Constantes.FIRMA_PENDIENTE)) {
            p.setEstado(Constantes.FIRMA_VENCIDO);
            firmas.save(p);
        }
    }

    /**
     * Valida el código ingresado. Si es correcto registra la firma (estado firmado + fecha y hora).
     * noRollbackFor: aunque lance error de negocio, deben QUEDAR guardados el contador de intentos,
     * el estado 'vencido' y el código nuevo (si no, el rollback los borraría).
     */
    @Transactional(noRollbackFor = ReglaNegocioException.class)
    public Firma validar(String docTipo, Integer referenciaId, String firmante, String codigoIngresado) {
        if (codigoIngresado == null || !codigoIngresado.matches("\\d{6}"))
            throw new ReglaNegocioException("El código debe tener 6 dígitos");

        Firma f = firmas.findFirstByDocTipoAndReferenciaIdAndFirmanteOrderByIdFirmaDesc(docTipo, referenciaId, firmante)
                .orElseThrow(() -> new ReglaNegocioException(
                        "No hay un código solicitado para este documento. Solicite uno nuevo"));

        if (Constantes.FIRMA_FIRMADO.equals(f.getEstado()))
            throw new ReglaNegocioException("Este documento ya fue firmado; un código solo se usa una vez");
        if (Constantes.FIRMA_VENCIDO.equals(f.getEstado()))
            throw new ReglaNegocioException("El código está vencido. Solicite uno nuevo");

        LocalDateTime ahora = LocalDateTime.now(clock);
        if (ahora.isAfter(f.getEnviadoEl().plusMinutes(minutosVigencia))) {          // RN-06: 10 minutos
            f.setEstado(Constantes.FIRMA_VENCIDO);
            firmas.save(f);
            throw new ReglaNegocioException("El código está vencido. Solicite uno nuevo");
        }

        boolean coincide = MessageDigest.isEqual(
                f.getCodigoOtp().getBytes(StandardCharsets.UTF_8),
                codigoIngresado.getBytes(StandardCharsets.UTF_8));
        if (!coincide) {
            f.setIntentosFallidos(f.getIntentosFallidos() + 1);
            if (f.getIntentosFallidos() >= maxIntentos) {                            // RN-11
                f.setEstado(Constantes.FIRMA_VENCIDO);
                firmas.save(f);
                generar(docTipo, referenciaId, firmante, f.getNombreFirmante(), f.getCelularDestino());
                throw new ReglaNegocioException("Código incorrecto. Superó los " + maxIntentos
                        + " intentos: se envió un nuevo código a su WhatsApp");
            }
            firmas.save(f);
            int quedan = maxIntentos - f.getIntentosFallidos();
            throw new ReglaNegocioException("Código incorrecto. Le quedan " + quedan
                    + (quedan == 1 ? " intento" : " intentos"));
        }

        f.setEstado(Constantes.FIRMA_FIRMADO);
        f.setFirmadoEl(ahora);
        log.info("Firma registrada: doc={} ref={} firmante={}", docTipo, referenciaId, firmante);
        return firmas.save(f);
    }
}