package com.wt3.billing;

import java.math.BigDecimal;
import java.text.DecimalFormat;
import java.text.DecimalFormatSymbols;
import java.util.Locale;

/** Formatting helpers for the view layer, using Indian digit grouping (1,42,000.00). */
public final class Money {

    private static final String AMOUNT_PATTERN = "##,##,##,##0.00";
    private static final String UNIT_PATTERN = "##,##,##,##0.##";

    private Money() {
    }

    /** Formats a rupee amount with two decimals, e.g. {@code 1,420.00}. */
    public static String amount(BigDecimal value) {
        return format(value, AMOUNT_PATTERN);
    }

    /** Formats a unit count without trailing zeros, e.g. {@code 300} or {@code 12.5}. */
    public static String units(BigDecimal value) {
        return format(value, UNIT_PATTERN);
    }

    private static String format(BigDecimal value, String pattern) {
        if (value == null) {
            return "0";
        }
        // DecimalFormat is not thread safe, so a fresh instance is created per call.
        DecimalFormat formatter = new DecimalFormat(pattern, DecimalFormatSymbols.getInstance(Locale.US));
        return formatter.format(value);
    }
}
