package co.sena.fem.util;

import java.util.List;

/** Valores de los campos de estado, iguales a los CHECK de la base de datos. */
public final class Constantes {
    private Constantes() { }

    // prestamo.estado
    public static final String SOLICITADO = "solicitado";
    public static final String APROBADO = "aprobado";
    public static final String EN_PAGO = "en_pago";
    public static final String PAGADO = "pagado";
    /** Estados que comprometen la capacidad de endeudamiento (RN-05). */
    public static final List<String> VIGENTES = List.of(SOLICITADO, APROBADO, EN_PAGO);
    /** Estados que se descuentan por nómina (RN-09). */
    public static final List<String> DESCONTABLES = List.of(APROBADO, EN_PAGO);

    // plan_pago.estado
    public static final String CUOTA_PENDIENTE = "pendiente";
    public static final String CUOTA_PAGADA = "pagada";

    // firma.estado
    public static final String FIRMA_PENDIENTE = "pendiente";
    public static final String FIRMA_FIRMADO = "firmado";
    public static final String FIRMA_VENCIDO = "vencido";

    // firma.doc_tipo y firma.firmante
    public static final String DOC_PRESTAMO = "prestamo";
    public static final String DOC_ACTUALIZACION = "actualizacion_datos";
    public static final String EMPLEADO = "empleado";
    public static final String GERENTE = "gerente";

    // actualizacion_datos.estado
    public static final String ACT_PENDIENTE = "pendiente";
    public static final String ACT_FIRMADA = "firmada";
    public static final String ACT_CANCELADA = "cancelada";

    // usuario.rol
    public static final String ROL_RESPONSABLE = "responsable";
    public static final String ROL_GERENTE = "gerente";

    // descuento_nomina.concepto
    public static final String CONCEPTO_APORTE = "aporte";
    public static final String CONCEPTO_CUOTA = "cuota";

    public static final String REGEX_PERIODO = "^\\d{4}-(0[1-9]|1[0-2])$";
}