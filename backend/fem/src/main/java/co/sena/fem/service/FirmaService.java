package co.sena.fem.service;

import co.sena.fem.dto.FirmaEstadoResponse;
import co.sena.fem.dto.FirmaEstadoResponse.FirmaInfo;
import co.sena.fem.exception.ReglaNegocioException;
import co.sena.fem.model.Empleado;
import co.sena.fem.model.Prestamo;
import co.sena.fem.model.Usuario;
import co.sena.fem.repository.FirmaRepository;
import co.sena.fem.repository.PrestamoRepository;
import co.sena.fem.repository.UsuarioRepository;
import co.sena.fem.service.OtpService.OtpEnviado;
import co.sena.fem.util.Constantes;
import java.time.Clock;
import java.time.LocalDate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 *  el préstamo solo queda APROBADO con la firma del empleado Y la de la gerente.
 * Orden: primero el empleado y luego la gerente. Todo se verifica aquí, no en la interfaz.
 */
@Service
public class FirmaService {

    private static final String DOC = Constantes.DOC_PRESTAMO;

    private final PrestamoService prestamoService;
    private final PrestamoRepository prestamos;
    private final FirmaRepository firmas;
    private final UsuarioRepository usuarios;
    private final OtpService otp;
    private final Clock clock;

    public FirmaService(PrestamoService prestamoService, PrestamoRepository prestamos, FirmaRepository firmas, UsuarioRepository usuarios, OtpService otp, Clock clock) {
        this.prestamoService = prestamoService;
        this.prestamos = prestamos;
        this.firmas = firmas;
        this.usuarios = usuarios;
        this.otp = otp;
        this.clock = clock;
    }
    
    
    

    //Envía el código al empleado para que firme el documento. 
    @Transactional
    public FirmaEstadoResponse solicitarFirmas(Integer idPrestamo) {
        Prestamo p = prestamoService.obtener(idPrestamo);
        exigirSolicitado(p);
        if (firmado(idPrestamo, Constantes.EMPLEADO))
            throw new ReglaNegocioException("El empleado ya firmó este documento");
        Empleado e = p.getEmpleado();
        if (!e.isActivo())
            throw new ReglaNegocioException("El empleado está inactivo; no puede firmar el préstamo");
        OtpEnviado o = otp.generar(DOC, idPrestamo, Constantes.EMPLEADO, e.nombreCompleto(), e.getCelular());
        return estado(p, "Se envió un código por WhatsApp al empleado", o.codigoSimulado());
    }

    //Firma del empleado. Al firmar, el sistema envía el código a la gerente 
    @Transactional(noRollbackFor = ReglaNegocioException.class)
    public FirmaEstadoResponse firmarEmpleado(Integer idPrestamo, String codigo) {
        Prestamo p = prestamoService.obtener(idPrestamo);
        exigirSolicitado(p);
        Usuario gerente = gerente();                       // se verifica antes de consumir el código del empleado

        otp.validar(DOC, idPrestamo, Constantes.EMPLEADO, codigo);

        OtpEnviado o;
        try {
            o = otp.generar(DOC, idPrestamo, Constantes.GERENTE, gerente.getNombre(), gerente.getCelular());
        } catch (ReglaNegocioException ex) {
            // La firma del empleado ya quedó registrada; el código de la gerente se puede reenviar después.
            throw new ReglaNegocioException("Firma del empleado registrada, pero no se pudo enviar el código "
                    + "a la gerente: " + ex.getMessage() + ". Use «Reenviar código» cuando se corrija.");
        }
        return estado(p, "Firma del empleado registrada. Se envió un código por WhatsApp a la gerente",
                o.codigoSimulado());
    }

    //Firma de la gerente. Con las dos firmas el préstamo pasa a APROBADO 
    @Transactional(noRollbackFor = ReglaNegocioException.class)
    public FirmaEstadoResponse firmarGerente(Integer idPrestamo, String codigo) {
        Prestamo p = prestamoService.obtener(idPrestamo);
        exigirSolicitado(p);
        if (!firmado(idPrestamo, Constantes.EMPLEADO))
            throw new ReglaNegocioException("Primero debe firmar el empleado; después firma la gerente");

        otp.validar(DOC, idPrestamo, Constantes.GERENTE, codigo);

        boolean aprobado = aprobarSiCompleto(p);
        return estado(p, aprobado ? "Préstamo APROBADO: tiene las dos firmas" : "Firma de la gerente registrada", null);
    }

    //Reenvío manual de un código (botón "Reenviar"); invalida el anterior. 
    @Transactional
    public FirmaEstadoResponse reenviarCodigo(Integer idPrestamo, String firmante) {
        Prestamo p = prestamoService.obtener(idPrestamo);
        exigirSolicitado(p);
        OtpEnviado o;
        if (Constantes.EMPLEADO.equals(firmante)) {
            if (firmado(idPrestamo, Constantes.EMPLEADO))
                throw new ReglaNegocioException("El empleado ya firmó este documento");
            Empleado e = p.getEmpleado();
            o = otp.generar(DOC, idPrestamo, Constantes.EMPLEADO, e.nombreCompleto(), e.getCelular());
        } else if (Constantes.GERENTE.equals(firmante)) {
            if (!firmado(idPrestamo, Constantes.EMPLEADO))
                throw new ReglaNegocioException("Primero debe firmar el empleado; después firma la gerente");
            if (firmado(idPrestamo, Constantes.GERENTE))
                throw new ReglaNegocioException("La gerente ya firmó este documento");
            Usuario g = gerente();
            o = otp.generar(DOC, idPrestamo, Constantes.GERENTE, g.getNombre(), g.getCelular());
        } else {
            throw new ReglaNegocioException("El firmante debe ser 'empleado' o 'gerente'");
        }
        return estado(p, "Se envió un nuevo código por WhatsApp", o.codigoSimulado());
    }

    @Transactional(readOnly = true)
    public FirmaEstadoResponse estadoFirmas(Integer idPrestamo) {
        return estado(prestamoService.obtener(idPrestamo), null, null);
    }

    

    //verifica las DOS firmas en la base de datos antes de aprobar. 
    private boolean aprobarSiCompleto(Prestamo p) {
        if (firmado(p.getIdPrestamo(), Constantes.EMPLEADO) && firmado(p.getIdPrestamo(), Constantes.GERENTE)) {
            p.setEstado(Constantes.APROBADO);
            p.setFechaAprobacion(LocalDate.now(clock));
            prestamos.save(p);
            return true;
        }
        return false;
    }

    private void exigirSolicitado(Prestamo p) {
        if (!Constantes.SOLICITADO.equals(p.getEstado()))
            throw new ReglaNegocioException("El préstamo ya no está en estado 'solicitado' (estado actual: "
                    + p.getEstado() + "); no admite más firmas");
    }

    private boolean firmado(Integer idPrestamo, String firmante) {
        return firmas.existsByDocTipoAndReferenciaIdAndFirmanteAndEstado(
                DOC, idPrestamo, firmante, Constantes.FIRMA_FIRMADO);
    }

    private Usuario gerente() {
        return usuarios.findFirstByRolAndActivoTrueOrderByIdUsuario(Constantes.ROL_GERENTE)
                .orElseThrow(() -> new ReglaNegocioException("No hay una gerente activa registrada para firmar"));
    }

    private FirmaEstadoResponse estado(Prestamo p, String mensaje, String codigoSimulado) {
        return new FirmaEstadoResponse(p.getIdPrestamo(), p.getEstado(),
                info(p.getIdPrestamo(), Constantes.EMPLEADO), info(p.getIdPrestamo(), Constantes.GERENTE),
                mensaje, codigoSimulado);
    }

    private FirmaInfo info(Integer idPrestamo, String firmante) {
        return firmas.findFirstByDocTipoAndReferenciaIdAndFirmanteOrderByIdFirmaDesc(DOC, idPrestamo, firmante)
                .map(f -> new FirmaInfo(f.getNombreFirmante(), f.getEstado(), f.getEnviadoEl(), f.getFirmadoEl()))
                .orElse(new FirmaInfo(null, "sin_solicitar", null, null));
    }
}