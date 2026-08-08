package com.wt3.billing;

import java.math.BigDecimal;

/** One slab of a calculated bill: how many units landed in it and what they cost. */
public final class BillLine {

    private final Tariff slab;
    private final BigDecimal units;
    private final BigDecimal amount;
    private final BigDecimal share;

    BillLine(Tariff slab, BigDecimal units, BigDecimal amount, BigDecimal share) {
        this.slab = slab;
        this.units = units;
        this.amount = amount;
        this.share = share;
    }

    public Tariff getSlab() {
        return slab;
    }

    /** Units billed inside this slab. */
    public BigDecimal getUnits() {
        return units;
    }

    /** Cost of the units billed inside this slab, rounded to paise. */
    public BigDecimal getAmount() {
        return amount;
    }

    /** Percentage of the total consumption that fell into this slab (0 - 100). */
    public BigDecimal getShare() {
        return share;
    }

    /** {@code true} when the consumption actually reached this slab. */
    public boolean isApplied() {
        return units.signum() > 0;
    }
}
