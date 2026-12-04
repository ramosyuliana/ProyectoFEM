package co.sena.fem.service;

import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Firma;
import co.sena.fem.model.PlanPago;
import co.sena.fem.model.Prestamo;
import co.sena.fem.repository.FirmaRepository;
import co.sena.fem.repository.PlanPagoRepository;
import co.sena.fem.util.Constantes;
import co.sena.fem.util.Formato;
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.time.format.DateTimeFormatter;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

//Documento del préstamo (datos, plan de pagos y bloque de firmas) exportado a PDF. 
@Service
public class PdfService {

    private static final DateTimeFormatter FECHA = DateTimeFormatter.ofPattern("dd/MM/yyyy");
    private static final DateTimeFormatter FECHA_HORA = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
    private static final Color VERDE = new Color(0x39, 0xA9, 0x00);

    private final PrestamoService prestamoService;
    private final PlanPagoRepository planes;
    private final FirmaRepository firmas;

    public PdfService(PrestamoService prestamoService, PlanPagoRepository planes, FirmaRepository firmas) {
        this.prestamoService = prestamoService;
        this.planes = planes;
        this.firmas = firmas;
    }
    
    

    @Transactional(readOnly = true)
    public byte[] generar(Integer idPrestamo) {
        Prestamo p = prestamoService.obtener(idPrestamo);
        Firma fe = firmaValida(idPrestamo, Constantes.EMPLEADO);
        Firma fg = firmaValida(idPrestamo, Constantes.GERENTE);
        // Solo se exporta firmado por AMBOS 
        if (fe == null || fg == null || Constantes.SOLICITADO.equals(p.getEstado())) {
            throw new ReglaNegocioException(
                "El documento solo se puede exportar cuando tiene las dos firmas (empleado y gerente)");
        }
        List<PlanPago> plan = planes.findByPrestamo_IdPrestamoOrderByNumero(idPrestamo);

        try {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            Document doc = new Document(PageSize.A4, 40, 40, 40, 40);
            PdfWriter.getInstance(doc, out);
            doc.open();

            Font h1 = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 16, VERDE);
            Font h2 = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11);
            Font txt = FontFactory.getFont(FontFactory.HELVETICA, 10);
            Font peq = FontFactory.getFont(FontFactory.HELVETICA, 8);
            Font enc = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 8, Color.WHITE);

            Paragraph t = new Paragraph("FONDO DE EMPLEADOS FEM", h1);
            t.setAlignment(Element.ALIGN_CENTER);
            doc.add(t);
            Paragraph st = new Paragraph("Pagaré y contrato de préstamo No. " + p.getIdPrestamo(), h2);
            st.setAlignment(Element.ALIGN_CENTER);
            st.setSpacingAfter(12);
            doc.add(st);

            // --- Deudor
            doc.add(new Paragraph("Datos del deudor", h2));
            doc.add(parClaveValor(new String[][] {
                {"Nombre", p.getEmpleado().nombreCompleto()},
                {"Documento", p.getEmpleado().getDocumento()},
                {"Cargo", p.getEmpleado().getCargo().getNombre()},
                {"Celular", p.getEmpleado().getCelular()},
            }, txt));

            // --- Condiciones
            Paragraph c = new Paragraph("Condiciones del préstamo", h2);
            c.setSpacingBefore(10);
            doc.add(c);
            doc.add(parClaveValor(new String[][] {
                {"Tipo de préstamo", p.getTipo().getNombre()},
                {"Monto", Formato.formato(p.getMonto())},
                {"Plazo", p.getPlazoMeses() + " meses"},
                {"Tasa mensual", p.getTasa().toPlainString() + " %"},
                {"Cuota mensual",Formato.formato(p.getCuotaMensual())},
                {"Descuento por nómina", p.isDescuentaNomina() ? "Sí (libranza)" : "No"},
                {"Fecha de solicitud", p.getFechaSolicitud().format(FECHA)},
                {"Fecha de aprobación", p.getFechaAprobacion() == null ? "-" : p.getFechaAprobacion().format(FECHA)},
                {"Estado", p.getEstado().toUpperCase()},
            }, txt));

            // --- Plan de pagos
            Paragraph pp = new Paragraph("Plan de pagos", h2);
            pp.setSpacingBefore(10);
            pp.setSpacingAfter(4);
            doc.add(pp);
            PdfPTable tabla = new PdfPTable(new float[] {1f, 2.2f, 2.4f, 2.2f, 2.4f, 2.6f});
            tabla.setWidthPercentage(100);
            tabla.setHeaderRows(1);
            for (String h : new String[] {"No.", "Vence", "Cuota", "Interés", "Abono a capital", "Saldo"}) {
                PdfPCell hc = new PdfPCell(new Phrase(h, enc));
                hc.setBackgroundColor(VERDE);
                hc.setHorizontalAlignment(Element.ALIGN_CENTER);
                tabla.addCell(hc);
            }
            for (PlanPago q : plan) {
                tabla.addCell(celda(String.valueOf(q.getNumero()), peq, Element.ALIGN_CENTER));
                tabla.addCell(celda(q.getFechaVencimiento().format(FECHA), peq, Element.ALIGN_CENTER));
                tabla.addCell(celda(Formato.formato(q.getValorCuota()), peq, Element.ALIGN_RIGHT));
                tabla.addCell(celda(Formato.formato(q.getInteres()), peq, Element.ALIGN_RIGHT));
                tabla.addCell(celda(Formato.formato(q.getAbonoCapital()), peq, Element.ALIGN_RIGHT));
                tabla.addCell(celda(Formato.formato(q.getSaldo()), peq, Element.ALIGN_RIGHT));
            }
            doc.add(tabla);

            // --- Bloque de firmas (RF-24: nombre, fecha/hora y código con que firmó cada uno)
            Paragraph fh = new Paragraph("Firmas", h2);
            fh.setSpacingBefore(14);
            fh.setSpacingAfter(4);
            doc.add(fh);
            PdfPTable fir = new PdfPTable(2);
            fir.setWidthPercentage(100);
            fir.setKeepTogether(true);
            fir.addCell(bloqueFirma("DEUDOR (empleado)", fe, txt, h2));
            fir.addCell(bloqueFirma("GERENTE del fondo", fg, txt, h2));
            doc.add(fir);

            Paragraph nota = new Paragraph("Documento firmado electrónicamente con un código de un solo uso "
                    + "enviado por WhatsApp. Escenario académico SENA - ADSO.", peq);
            nota.setSpacingBefore(10);
            doc.add(nota);

            doc.close();
            return out.toByteArray();
        } catch (DocumentException e) {
            throw new ReglaNegocioException("No se pudo generar el PDF del préstamo");
        }
    }

    private Firma firmaValida(Integer idPrestamo, String firmante) {
        return firmas.findFirstByDocTipoAndReferenciaIdAndFirmanteAndEstadoOrderByIdFirmaDesc(
                Constantes.DOC_PRESTAMO, idPrestamo, firmante, Constantes.FIRMA_FIRMADO).orElse(null);
    }

    private PdfPCell bloqueFirma(String titulo, Firma f, Font txt, Font negrita) {
        PdfPCell cell = new PdfPCell();
        cell.setPadding(8);
        cell.addElement(new Paragraph(titulo, negrita));
        cell.addElement(new Paragraph("Nombre: " + f.getNombreFirmante(), txt));
        cell.addElement(new Paragraph("Fecha y hora: " + f.getFirmadoEl().format(FECHA_HORA), txt));
        cell.addElement(new Paragraph("Código de firma: " + f.getCodigoOtp(), txt));
        return cell;
    }

    private PdfPTable parClaveValor(String[][] filas, Font f) {
        PdfPTable t = new PdfPTable(new float[] {1.4f, 3f});
        t.setWidthPercentage(100);
        for (String[] fila : filas) {
            PdfPCell k = new PdfPCell(new Phrase(fila[0], FontFactory.getFont(FontFactory.HELVETICA_BOLD, 10)));
            k.setBorder(0);
            PdfPCell v = new PdfPCell(new Phrase(fila[1], f));
            v.setBorder(0);
            t.addCell(k);
            t.addCell(v);
        }
        return t;
    }

    private PdfPCell celda(String texto, Font f, int alineacion) {
        PdfPCell c = new PdfPCell(new Phrase(texto, f));
        c.setHorizontalAlignment(alineacion);
        return c;
    }
}