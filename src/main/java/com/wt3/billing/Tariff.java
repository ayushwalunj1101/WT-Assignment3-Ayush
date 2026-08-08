package com.wt3.billing;

import java.math.BigDecimal;

/**
 * The slab-wise tariff card used to bill a connection.
 *
 * <p>Slabs are applied progressively: only the units that fall inside a slab are
 * charged at that slab's rate. The last slab is unbounded.</p>
 */
public enum Tariff {

    SLAB_1("First 50 units", "1 - 50", new BigDecimal("50"), new BigDecimal("3.50")),
    SLAB_2("Next 100 units", "51 - 150", new BigDecimal("100"), new BigDecimal("4.00")),
    SLAB_3("Next 100 units", "151 - 250", new BigDecimal("100"), new BigDecimal("5.20")),
    SLAB_4("Above 250 units", "251 and above", null, new BigDecimal("6.50"));

    private final String label;
    private final String range;
    private final BigDecimal capacity;
    private final BigDecimal rate;

    Tariff(String label, String range, BigDecimal capacity, BigDecimal rate) {
        this.label = label;
        this.range = range;
        this.capacity = capacity;
        this.rate = rate;
    }

    /** Human readable name of the slab, e.g. {@code "Next 100 units"}. */
    public String getLabel() {
        return label;
    }

    /** The unit range covered by the slab, e.g. {@code "51 - 150"}. */
    public String getRange() {
        return range;
    }

    /** How many units this slab can absorb, or {@code null} when unbounded. */
    public BigDecimal getCapacity() {
        return capacity;
    }

    /** Price per unit charged inside this slab, in rupees. */
    public BigDecimal getRate() {
        return rate;
    }

    /** {@code true} for the final slab, which absorbs every remaining unit. */
    public boolean isUnbounded() {
        return capacity == null;
    }

    /** 1-based position of the slab, handy for CSS hooks in the view. */
    public int getPosition() {
        return ordinal() + 1;
    }
}
