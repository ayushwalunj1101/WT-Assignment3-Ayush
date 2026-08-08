<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.wt3.billing.Bill" %>
<%@ page import="com.wt3.billing.BillLine" %>
<%@ page import="com.wt3.billing.Money" %>
<%@ page import="com.wt3.billing.Tariff" %>
<%!
    /** Minimal HTML escaping so the echoed input can never break out of an attribute. */
    private static String esc(String value) {
        if (value == null) {
            return "";
        }
        StringBuilder out = new StringBuilder(value.length() + 16);
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            switch (c) {
                case '&':  out.append("&amp;");  break;
                case '<':  out.append("&lt;");   break;
                case '>':  out.append("&gt;");   break;
                case '"':  out.append("&quot;"); break;
                case '\'': out.append("&#39;");  break;
                default:   out.append(c);
            }
        }
        return out.toString();
    }
%>
<%
    String ctx = request.getContextPath();
    Bill bill = (Bill) request.getAttribute("bill");
    String error = (String) request.getAttribute("error");
    String entered = (String) request.getAttribute("units");
    if (entered == null) {
        entered = "";
    }
%>
<!DOCTYPE html>
<html lang="en" data-theme="light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="description" content="Slab-wise electricity bill calculator built with Java Servlet and JSP.">
    <meta name="color-scheme" content="light dark">
    <title>Electricity Bill Calculator</title>
    <link rel="icon" href="data:image/svg+xml,%3Csvg%20xmlns='http://www.w3.org/2000/svg'%20viewBox='0%200%2024%2024'%3E%3Cpath%20fill='%23f59e0b'%20d='M13%202%204%2014h6l-1%208%209-12h-6z'/%3E%3C/svg%3E">
    <link rel="stylesheet" href="<%= ctx %>/assets/css/style.css">
    <script>
        /* Resolve the theme before first paint so there is no flash. */
        (function () {
            var stored = null;
            try { stored = localStorage.getItem("wt3-theme"); } catch (ignored) {}
            var dark = window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches;
            document.documentElement.setAttribute("data-theme", stored || (dark ? "dark" : "light"));
        })();
    </script>
</head>
<body>

<header>
    <div class="wrap topbar">
        <a class="brand" href="<%= ctx %>/">
            <span class="brand__mark" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="currentColor"><path d="M13 2 4 14h6l-1 8 9-12h-6z"/></svg>
            </span>
            <span>
                <span class="brand__name">Ampere</span>
                <span class="brand__sub">Bill Calculator</span>
            </span>
        </a>
        <button type="button" class="icon-btn" data-theme-toggle aria-label="Switch theme">
            <svg class="icon-sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"
                 stroke-linecap="round" aria-hidden="true">
                <circle cx="12" cy="12" r="4"/>
                <path d="M12 2v2m0 16v2M4.9 4.9l1.4 1.4m11.4 11.4 1.4 1.4M2 12h2m16 0h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>
            </svg>
            <svg class="icon-moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"
                 stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/>
            </svg>
        </button>
    </div>
</header>

<main>
    <div class="wrap">

        <section class="hero">
            <h1>Electricity bill calculator</h1>
            <p>Enter the units consumed this period and get a slab-wise breakdown of what you owe.</p>
        </section>

        <div class="layout">

            <!-- ------------------------- input column ------------------------- -->
            <div class="stack">

                <form class="card form-card" method="post" action="<%= ctx %>/calculate" novalidate>
                    <label class="field__label" for="units">Units consumed</label>
                    <span class="field__hint">Total reading for the billing period.</span>

                    <div class="input">
                        <input type="number" id="units" name="units" inputmode="decimal"
                               min="0" max="1000000" step="any" placeholder="0"
                               value="<%= esc(entered) %>"
                               <%= bill == null ? "data-autofocus" : "" %>>
                        <span class="input__suffix">kWh</span>
                    </div>

                    <% if (error != null) { %>
                    <p class="alert" role="alert">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9"
                             stroke-linecap="round" aria-hidden="true">
                            <circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.2h.01"/>
                        </svg>
                        <span><%= esc(error) %></span>
                    </p>
                    <% } %>

                    <button type="submit" class="btn">
                        Calculate bill
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"
                             stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                            <path d="M5 12h13m-5-6 6 6-6 6"/>
                        </svg>
                    </button>
                </form>

                <section class="card">
                    <h2 class="card__title">Tariff</h2>
                    <div class="tariff">
                        <% for (Tariff slab : Tariff.values()) { %>
                        <div class="tariff__row">
                            <span class="dot" style="--c: var(--s<%= slab.getPosition() %>)" aria-hidden="true"></span>
                            <span class="tariff__label">
                                <%= slab.getLabel() %>
                                <small class="tariff__range"><%= slab.getRange() %></small>
                            </span>
                            <span class="tariff__rate">&#8377;<%= Money.amount(slab.getRate()) %><small>/unit</small></span>
                        </div>
                        <% } %>
                    </div>
                </section>

            </div>

            <!-- ------------------------- result column ------------------------- -->
            <% if (bill == null) { %>

            <section class="empty" aria-live="polite">
                <span class="empty__mark" aria-hidden="true">
                    <svg viewBox="0 0 24 24" fill="currentColor"><path d="M13 2 4 14h6l-1 8 9-12h-6z"/></svg>
                </span>
                <strong>No bill yet</strong>
                <p>Type the units you have consumed and the breakdown will appear here.</p>
            </section>

            <% } else { %>

            <section class="card rise" data-result aria-live="polite">
                <div class="result">

                    <div>
                        <p class="total__label">Amount payable</p>
                        <p class="total__amount">
                            <span class="rupee">&#8377;</span>
                            <span data-count="<%= bill.getTotal() %>"><%= Money.amount(bill.getTotal()) %></span>
                        </p>

                        <div class="meta">
                            <span class="chip">Units <b><%= Money.units(bill.getUnits()) %></b></span>
                            <span class="chip">Slabs used <b><%= bill.getSlabsUsed() %> of 4</b></span>
                            <span class="chip">Average <b>&#8377;<%= Money.amount(bill.getAverageRate()) %></b> /unit</span>
                        </div>

                        <% if (bill.getUnits().signum() > 0) { %>
                        <div class="bar" role="img"
                             aria-label="How the consumption is spread across the tariff slabs">
                            <% for (BillLine line : bill.getLines()) {
                                   if (line.isApplied()) { %>
                            <span style="--w: <%= line.getShare() %>%; --c: var(--s<%= line.getSlab().getPosition() %>)"></span>
                            <%     }
                               } %>
                        </div>
                        <% } %>
                    </div>

                    <div>
                        <h2 class="card__title">Breakdown</h2>
                        <div class="table-scroll">
                            <table>
                                <thead>
                                    <tr>
                                        <th scope="col">Slab</th>
                                        <th scope="col">Units</th>
                                        <th scope="col">Rate</th>
                                        <th scope="col">Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <% for (BillLine line : bill.getLines()) {
                                       Tariff slab = line.getSlab(); %>
                                    <tr class="<%= line.isApplied() ? "" : "is-idle" %>">
                                        <td>
                                            <span class="slab-name">
                                                <span class="dot" style="--c: var(--s<%= slab.getPosition() %>)"
                                                      aria-hidden="true"></span>
                                                <span>
                                                    <%= slab.getLabel() %>
                                                    <small><%= slab.getRange() %></small>
                                                </span>
                                            </span>
                                        </td>
                                        <td><%= Money.units(line.getUnits()) %></td>
                                        <td>&#8377;<%= Money.amount(slab.getRate()) %></td>
                                        <td><%= line.isApplied()
                                                    ? "&#8377;" + Money.amount(line.getAmount())
                                                    : "&mdash;" %></td>
                                    </tr>
                                <% } %>
                                </tbody>
                                <tfoot>
                                    <tr>
                                        <td>Total</td>
                                        <td><%= Money.units(bill.getUnits()) %></td>
                                        <td></td>
                                        <td>&#8377;<%= Money.amount(bill.getTotal()) %></td>
                                    </tr>
                                </tfoot>
                            </table>
                        </div>

                        <p class="note">
                            Slabs are charged progressively &mdash; only the units falling inside a slab are
                            billed at that slab&#39;s rate.
                        </p>

                        <div class="actions">
                            <button type="button" class="btn btn--ghost" data-print>
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"
                                     stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                    <path d="M6 9V3h12v6M6 18H4v-6h16v6h-2M8 14h8v7H8z"/>
                                </svg>
                                Print bill
                            </button>
                            <a class="btn btn--ghost" href="<%= ctx %>/">Start over</a>
                        </div>
                    </div>

                </div>
            </section>

            <% } %>

        </div>
    </div>
</main>

<footer class="foot">
    <div class="wrap">
        <span>WT3 &middot; Electricity Bill Calculator</span>
        <span>Java Servlet &middot; JSP</span>
    </div>
</footer>

<script src="<%= ctx %>/assets/js/app.js"></script>
</body>
</html>
