package co.sena.fem.integration;

import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.util.Celulares;
import com.fasterxml.jackson.databind.JsonNode;
import java.util.LinkedHashMap;
import java.util.Map;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

/**
 * Cliente de bajo nivel para Evolution API v2 (WhatsApp por Baileys, corre en Docker).
 * Documentación: https://doc.evolution-api.com/v2
 *
 * La URL, la instancia y la apikey se leen de la configuración (variables de entorno o
 * fem-local.properties): no se escriben fijas en el código (requisito de seguridad del taller).
 */
@Slf4j
@Component
@ConditionalOnProperty(name = "fem.whatsapp.modo", havingValue = "evolution")
public class EvolutionApi {

    private final RestClient rest;
    private final String instancia;

    public EvolutionApi(@Value("${fem.whatsapp.evolution.url}") String url,
                        @Value("${fem.whatsapp.evolution.instance}") String instancia,
                        @Value("${fem.whatsapp.evolution.apikey:}") String apikey) {
        if (apikey == null || apikey.isBlank()) {
            throw new IllegalStateException("Falta la apikey de Evolution API: defina EVOLUTION_APIKEY "
                    + "o fem.whatsapp.evolution.apikey en fem-local.properties");
        }
        SimpleClientHttpRequestFactory tiempos = new SimpleClientHttpRequestFactory();
        tiempos.setConnectTimeout(5_000);
        tiempos.setReadTimeout(20_000);
        this.rest = RestClient.builder()
                .baseUrl(url)
                .requestFactory(tiempos)
                .defaultHeader("apikey", apikey)
                .build();
        this.instancia = instancia;
        log.info("[WHATSAPP-EVOLUTION] Usando {} · instancia '{}'", url, instancia);
    }

    public String instancia() { return instancia; }

    /** POST /message/sendText/{instancia}. El número va con indicativo y solo dígitos (573001234567). */
    public void enviarTexto(String numero, String texto) {
        try {
            rest.post().uri("/message/sendText/{i}", instancia)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(Map.of("number", numero, "text", texto))
                    .retrieve().toBodilessEntity();
        } catch (HttpClientErrorException e) {
            log.error("[WHATSAPP-EVOLUTION] Rechazó el envío ({}): {}", e.getStatusCode(), e.getResponseBodyAsString());
            if (e.getStatusCode() == HttpStatus.NOT_FOUND)
                throw new ReglaNegocioException("WhatsApp no está conectado: vincule el número en «Conexión WhatsApp»");
            if (e.getStatusCode() == HttpStatus.UNAUTHORIZED || e.getStatusCode() == HttpStatus.FORBIDDEN)
                throw new ReglaNegocioException("La clave de Evolution API no es válida. Revise la configuración");
            if (e.getResponseBodyAsString().contains("\"exists\":false"))
                throw new ReglaNegocioException("El celular " + Celulares.enmascarar(numero)
                        + " no tiene WhatsApp. Actualice el número registrado");
            throw new ReglaNegocioException("WhatsApp rechazó el mensaje. Verifique que el celular "
                    + "tenga WhatsApp y que el número del fondo esté conectado");
        } catch (RestClientException e) {
            // Evolution responde 500 (no 4xx) si la instancia está desconectada: se consulta el estado
            // para decirle al usuario la causa real.
            log.error("[WHATSAPP-EVOLUTION] Falló el envío: {}", e.getMessage());
            Object estado = estado().get("estado");
            if ("sin_servicio".equals(estado))
                throw new ReglaNegocioException("No se pudo contactar el servicio de WhatsApp. "
                        + "Verifique que Evolution API esté encendido");
            if (!"open".equals(estado))
                throw new ReglaNegocioException("WhatsApp no está conectado: vincule el número en «Conexión WhatsApp»");
            throw new ReglaNegocioException("No se pudo enviar el código por WhatsApp. Intente de nuevo");
        }
    }

    /**
     * Estado de la instancia: "open" (conectado), "connecting" (esperando QR), "close"
     * o "no_existe". Si está conectada incluye el número y el nombre del perfil.
     */
    public Map<String, Object> estado() {
        Map<String, Object> r = new LinkedHashMap<>();
        r.put("instancia", instancia);
        try {
            JsonNode n = rest.get().uri("/instance/connectionState/{i}", instancia).retrieve().body(JsonNode.class);
            r.put("estado", n == null ? "close" : n.path("instance").path("state").asText("close"));
        } catch (HttpClientErrorException.NotFound e) {
            r.put("estado", "no_existe");
            return r;
        } catch (RestClientException e) {
            r.put("estado", "sin_servicio");
            r.put("detalle", "Evolution API no responde. ¿Está encendido el contenedor de Docker?");
            return r;
        }
        if ("open".equals(r.get("estado"))) agregarPerfil(r);
        if ("connecting".equals(r.get("estado"))) agregarQrVigente(r);
        return r;
    }

    /**
     * Evolution renueva el QR cada ~20 s. Mientras la instancia está "connecting",
     * GET /instance/connect devuelve el QR vigente sin reiniciar la conexión.
     */
    private void agregarQrVigente(Map<String, Object> r) {
        try {
            JsonNode n = rest.get().uri("/instance/connect/{i}", instancia).retrieve().body(JsonNode.class);
            if (n != null && n.hasNonNull("base64")) r.put("qr", n.get("base64").asText());
            if (n != null && n.hasNonNull("pairingCode")) r.put("codigoVinculacion", n.get("pairingCode").asText());
        } catch (RestClientException e) {
            log.debug("No se pudo leer el QR vigente: {}", e.getMessage());
        }
    }

    /** Crea la instancia si no existe y devuelve el QR (data URL base64) para vincular el teléfono. */
    public Map<String, Object> conectar() {
        Object estado = estado().get("estado");
        if ("sin_servicio".equals(estado))
            throw new ReglaNegocioException("Evolution API no responde. Encienda el contenedor de Docker");
        if ("open".equals(estado)) return estado();
        if ("connecting".equals(estado)) return estado(); // ya trae el QR vigente
        try {
            if ("no_existe".equals(estado)) {
                rest.post().uri("/instance/create").contentType(MediaType.APPLICATION_JSON)
                        .body(Map.of("instanceName", instancia, "qrcode", true, "integration", "WHATSAPP-BAILEYS"))
                        .retrieve().toBodilessEntity();
                log.info("[WHATSAPP-EVOLUTION] Instancia '{}' creada", instancia);
            }
            JsonNode n = rest.get().uri("/instance/connect/{i}", instancia).retrieve().body(JsonNode.class);
            Map<String, Object> r = new LinkedHashMap<>();
            r.put("instancia", instancia);
            r.put("estado", "connecting");
            if (n != null && n.hasNonNull("base64")) r.put("qr", n.get("base64").asText());
            if (n != null && n.hasNonNull("pairingCode")) r.put("codigoVinculacion", n.get("pairingCode").asText());
            return r;
        } catch (RestClientException e) {
            log.error("[WHATSAPP-EVOLUTION] No se pudo generar el QR: {}", e.getMessage());
            throw new ReglaNegocioException("No se pudo generar el código QR de WhatsApp. Intente de nuevo");
        }
    }

    /** Cierra la sesión de WhatsApp (habrá que escanear un QR nuevo). */
    public void desconectar() {
        try {
            rest.delete().uri("/instance/logout/{i}", instancia).retrieve().toBodilessEntity();
        } catch (HttpClientErrorException e) {
            log.warn("[WHATSAPP-EVOLUTION] Logout: {}", e.getResponseBodyAsString());
        } catch (RestClientException e) {
            throw new ReglaNegocioException("Evolution API no responde. Encienda el contenedor de Docker");
        }
    }

    private void agregarPerfil(Map<String, Object> r) {
        try {
            JsonNode lista = rest.get().uri(u -> u.path("/instance/fetchInstances")
                    .queryParam("instanceName", instancia).build()).retrieve().body(JsonNode.class);
            JsonNode i = lista != null && lista.isArray() && !lista.isEmpty() ? lista.get(0) : null;
            if (i == null) return;
            String jid = i.path("ownerJid").asText("");
            if (!jid.isBlank()) r.put("numero", jid.split("@")[0]);
            if (i.hasNonNull("profileName")) r.put("perfil", i.get("profileName").asText());
        } catch (RestClientException e) {
            log.debug("No se pudo leer el perfil de la instancia: {}", e.getMessage());
        }
    }
}
