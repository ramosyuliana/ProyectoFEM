package co.sena.fem.integration;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Primary;
import org.springframework.stereotype.Component;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * Cliente de WhatsApp que usan los servicios. Decide en cada petición si el código se envía de verdad
 * (Evolution API) o se simula (solo log + se devuelve a la pantalla):
 *  - fem.whatsapp.modo=simulado            → siempre simulado.
 *  - fem.whatsapp.modo=evolution           → envío real, salvo que la app mande la cabecera
 *    X-Otp-Simulado: true (interruptor "Modo simulado OTP") y fem.whatsapp.permitir-simulado=true.
 */
@Primary
@Component
public class WhatsAppEnrutador implements WhatsAppClient {

    public static final String CABECERA = "X-Otp-Simulado";

    private final SimuladoWhatsAppClient simulado;
    private final ObjectProvider<MessageWhatsAppClient> real;
    private final boolean permitirSimulado;

    public WhatsAppEnrutador(SimuladoWhatsAppClient simulado, ObjectProvider<MessageWhatsAppClient> real,
                             @Value("${fem.whatsapp.permitir-simulado:true}") boolean permitirSimulado) {
        this.simulado = simulado;
        this.real = real;
        this.permitirSimulado = permitirSimulado;
    }

    @Override
    public void enviar(String celular, String mensaje) {
        if (esSimulado()) simulado.enviar(celular, mensaje);
        else real.getObject().enviar(celular, mensaje);
    }

    @Override
    public boolean esSimulado() {
        if (real.getIfAvailable() == null) return true;          // backend en modo simulado
        return permitirSimulado && pideSimulado();
    }

    private static boolean pideSimulado() {
        if (!(RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attrs)) return false;
        HttpServletRequest req = attrs.getRequest();
        return "true".equalsIgnoreCase(req.getHeader(CABECERA));
    }
}
