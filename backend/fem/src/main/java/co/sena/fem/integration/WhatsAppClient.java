package co.sena.fem.integration;

// Envío de mensajes por WhatsApp.
public interface WhatsAppClient {
    void enviar(String celular, String mensaje);

    // true si el envío es de mentiras (solo log); permite devolver el código en la respuesta para pruebas.
    boolean esSimulado();
}
