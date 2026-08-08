package com.wt3.billing;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

/**
 * Applies the {@link Tariff} slabs to a consumption figure.
 *
 * <p>The slabs are walked in order and each one absorbs as many of the remaining
 * units as its capacity allows, so a consumption of 300 units is billed as
 * 50 &times; 3.50 + 100 &times; 4.00 + 100 &times; 5.20 + 50 &times; 6.50 = Rs. 1420.00</p>
 */
public final class BillCalculator {

    private static final BigDecimal HUNDRED = new BigDecimal("100");

    private BillCalculator() {
    }

    /**
     * Bills the given consumption.
     *
     * @param units units consumed; must not be null or negative
     * @return the slab-wise breakdown and the amount payable
     */
    public static Bill calculate(BigDecimal units) {
        if (units == null || units.signum() < 0) {
            throw new IllegalArgumentException("Units consumed cannot be negative.");
        }

        List<BillLine> lines = new ArrayList<>(Tariff.values().length);
        BigDecimal remaining = units;
        BigDecimal total = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);

        for (Tariff slab : Tariff.values()) {
            BigDecimal billed = slab.isUnbounded() ? remaining : remaining.min(slab.getCapacity());
            BigDecimal amount = billed.multiply(slab.getRate()).setScale(2, RoundingMode.HALF_UP);
            BigDecimal share = units.signum() > 0
                    ? billed.multiply(HUNDRED).divide(units, 2, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO;

            lines.add(new BillLine(slab, billed, amount, share));
            total = total.add(amount);
            remaining = remaining.subtract(billed);
        }

        return new Bill(units, lines, total);
    }
}
