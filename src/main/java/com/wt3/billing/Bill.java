package com.wt3.billing;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Collections;
import java.util.List;

/** The result of billing a consumption figure against the {@link Tariff} card. */
public final class Bill {

    private final BigDecimal units;
    private final List<BillLine> lines;
    private final BigDecimal total;

    Bill(BigDecimal units, List<BillLine> lines, BigDecimal total) {
        this.units = units;
        this.lines = Collections.unmodifiableList(lines);
        this.total = total;
    }

    /** Units consumed during the billing period. */
    public BigDecimal getUnits() {
        return units;
    }

    /** One entry per slab, in tariff order, including slabs that were not reached. */
    public List<BillLine> getLines() {
        return lines;
    }

    /** Amount payable, in rupees. */
    public BigDecimal getTotal() {
        return total;
    }

    /** Effective price per unit once every slab is blended together. */
    public BigDecimal getAverageRate() {
        if (units.signum() <= 0) {
            return BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        }
        return total.divide(units, 2, RoundingMode.HALF_UP);
    }

    /** Number of slabs the consumption actually reached. */
    public int getSlabsUsed() {
        int used = 0;
        for (BillLine line : lines) {
            if (line.isApplied()) {
                used++;
            }
        }
        return used;
    }
}
