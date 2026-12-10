package co.sena.fem.integration;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

/** Plan B del taller: "SIMULAR el envío mostrando el código en pantalla o en el log". */
@Slf4j
@Component
// Siempre disponible: el enrutador (WhatsAppEnrutador) lo usa cuando el modo es simulado o la app lo pide.
public class SimuladoWhatsAppClient implements WhatsAppClient {

    @Override
    public void enviar(String celular, String mensaje) {
        log.info("[WHATSAPP SIMULADO] Para {}: {}", celular, mensaje);
    }

    @Override
    public boolean esSimulado() { return true; }
}
