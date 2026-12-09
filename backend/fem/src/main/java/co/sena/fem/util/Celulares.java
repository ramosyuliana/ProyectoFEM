package co.sena.fem.util;

/**
 * Formato único de celular: en la BD se guardan los 10 dígitos nacionales (3XXXXXXXXX);
 * el indicativo de país solo se agrega al enviar por WhatsApp.
 */
public final class Celulares {

    private Celulares() { }

    /** Quita espacios, guiones, "+" y el indicativo 57 si viene incluido. */
    public static String normalizar(String celular) {
        if (celular == null) return null;
        String d = celular.replaceAll("\\D", "");
        if (d.length() == 12 && d.startsWith("57")) d = d.substring(2);
        return d.isEmpty() ? celular.trim() : d;
    }

    /** Número que espera WhatsApp: indicativo + número nacional, solo dígitos (57300...). */
    public static String paraWhatsApp(String celular, String codigoPais) {
        String d = normalizar(celular);
        return d.length() == 10 ? codigoPais + d : d;
    }

    /** Últimos 4 dígitos, para el log sin exponer el número completo. */
    public static String enmascarar(String celular) {
        String d = celular == null ? "" : celular;
        return "******" + d.substring(Math.max(0, d.length() - 4));
    }
}
