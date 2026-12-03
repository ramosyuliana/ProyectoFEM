package co.sena.fem.util;

import java.math.BigDecimal;
import java.text.NumberFormat;
import java.util.Locale;

public final class Formato {
    private Formato() { }

    private static final Locale CO = Locale.of("es", "CO");

    public static String formato(BigDecimal v) {
        NumberFormat nf = NumberFormat.getCurrencyInstance(CO);
        nf.setMaximumFractionDigits(2);
        nf.setMinimumFractionDigits(0);
        return nf.format(v);
    }
}