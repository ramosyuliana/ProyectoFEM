package co.sena.fem.controller;

import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.integration.EvolutionApi;
import co.sena.fem.integration.WhatsAppClient;
import co.sena.fem.util.Celulares;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.web.bind.annotation.*;

/**
 * Conexión del número de WhatsApp del fondo (Evolution API): estado, QR para vincular,
 * desconexión y mensaje de prueba. En modo simulado solo informa el modo.
 */
@RestController
@RequestMapping("/api/whatsapp")
public class WhatsAppController {

    private final WhatsAppClient whatsapp;
    private final ObjectProvider<EvolutionApi> evolution;

    public WhatsAppController(WhatsAppClient whatsapp, ObjectProvider<EvolutionApi> evolution) {
        this.whatsapp = whatsapp;
        this.evolution = evolution;
    }

    @GetMapping("/estado")
    public Map<String, Object> estado() {
        EvolutionApi api = evolution.getIfAvailable();
        Map<String, Object> r = new LinkedHashMap<>();
        r.put("modo", api == null ? "simulado" : "evolution");
        if (api != null) r.putAll(api.estado());
        return r;
    }

    @PostMapping("/conectar")
    public Map<String, Object> conectar() {
        Map<String, Object> r = new LinkedHashMap<>();
        r.put("modo", "evolution");
        r.putAll(requerirEvolution().conectar());
        return r;
    }

    @PostMapping("/desconectar")
    public Map<String, Object> desconectar() {
        requerirEvolution().desconectar();
        return estado();
    }

    @PostMapping("/prueba")
    public Map<String, String> prueba(@RequestBody Map<String, String> body) {
        String celular = Celulares.normalizar(body.get("celular"));
        if (celular == null || !celular.matches("\\d{10}"))
            throw new ReglaNegocioException("Escriba un celular de 10 dígitos");
        whatsapp.enviar(celular, "Mensaje de prueba del Fondo de Empleados FEM: la conexión de WhatsApp funciona.");
        return Map.of("mensaje", whatsapp.esSimulado()
                ? "Modo simulado: el mensaje quedó en el log del servidor"
                : "Mensaje de prueba enviado por WhatsApp");
    }

    private EvolutionApi requerirEvolution() {
        EvolutionApi api = evolution.getIfAvailable();
        if (api == null)
            throw new ReglaNegocioException("El servidor está en modo simulado (fem.whatsapp.modo=simulado)");
        return api;
    }
}
