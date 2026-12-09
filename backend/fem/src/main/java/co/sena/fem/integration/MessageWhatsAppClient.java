package co.sena.fem.integration;

import co.sena.fem.util.Celulares;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

/** Envío real de los códigos OTP por WhatsApp usando Evolution API (fem.whatsapp.modo=evolution). */
@Slf4j
@Component
@ConditionalOnProperty(name = "fem.whatsapp.modo", havingValue = "evolution")
public class MessageWhatsAppClient implements WhatsAppClient {

    private final EvolutionApi evolution;
    private final String codigoPais;

    public MessageWhatsAppClient(EvolutionApi evolution,
                                 @Value("${fem.whatsapp.codigo-pais:57}") String codigoPais) {
        this.evolution = evolution;
        this.codigoPais = codigoPais;
    }

    @Override
    public void enviar(String celular, String mensaje) {
        String numero = Celulares.paraWhatsApp(celular, codigoPais);
        // Si falla lanza ReglaNegocioException: OtpService revierte la transacción y no queda código huérfano.
        evolution.enviarTexto(numero, mensaje);
        log.info("[WHATSAPP-EVOLUTION] Mensaje enviado a {}", Celulares.enmascarar(numero));
    }

    @Override
    public boolean esSimulado() {
        return false;
    }
}
