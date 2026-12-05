package co.sena.fem.controller;

import co.sena.fem.dto.CodigoRequest;
import co.sena.fem.dto.FirmaEstadoResponse;
import co.sena.fem.service.FirmaService;
import co.sena.fem.service.PdfService;
import jakarta.validation.Valid;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** Firma de documentos del préstamo con doble firma y exportación a PDF (RF-17 a RF-20, RF-24). */
@RestController
@RequestMapping("/api/prestamos/{id}")
public class FirmaController {
    private final FirmaService firmas;
    private final PdfService pdf;

    public FirmaController(FirmaService firmas, PdfService pdf) {
        this.firmas = firmas;
        this.pdf = pdf;
    }

    //Envía el código al empleado. 
    @PostMapping("/solicitar-firmas")
    public FirmaEstadoResponse solicitarFirmas(@PathVariable Integer id) { return firmas.solicitarFirmas(id); }

    @PostMapping("/firmar-empleado")
    public FirmaEstadoResponse firmarEmpleado(@PathVariable Integer id, @Valid @RequestBody CodigoRequest r) {
        return firmas.firmarEmpleado(id, r.codigo());
    }

    //Envio del codigo a whatsapp y aprobacion unicamente con ambas frmas
    @PostMapping("/firmar-gerente")
    public FirmaEstadoResponse firmarGerente(@PathVariable Integer id, @Valid @RequestBody CodigoRequest r) {
        return firmas.firmarGerente(id, r.codigo());
    }

    @PostMapping("/reenviar-codigo/{firmante}")
    public FirmaEstadoResponse reenviar(@PathVariable Integer id, @PathVariable String firmante) {
        return firmas.reenviarCodigo(id, firmante);
    }

    @GetMapping("/firmas")
    public FirmaEstadoResponse estado(@PathVariable Integer id) { return firmas.estadoFirmas(id); }

    //Exporta el documento ya firmado
    @GetMapping("/pdf")
    public ResponseEntity<byte[]> pdf(@PathVariable Integer id) {
        byte[] contenido = pdf.generar(id);
        HttpHeaders h = new HttpHeaders();
        h.setContentType(MediaType.APPLICATION_PDF);
        h.setContentDisposition(ContentDisposition.attachment().filename("Prestamo_" + id + "_firmado.pdf").build());
        return ResponseEntity.ok().headers(h).body(contenido);
    }
}
