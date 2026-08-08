package com.wt3.billing;

import java.io.IOException;
import java.math.BigDecimal;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * Accepts the units consumed, bills them against the slab tariff and forwards the
 * breakdown back to the page for rendering.
 */
@WebServlet(name = "electricityBillServlet", urlPatterns = {"/calculate"})
public class ElectricityBillServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** Guards against absurd input that would only produce an unreadable bill. */
    private static final BigDecimal MAX_UNITS = new BigDecimal("1000000");

    private static final String VIEW = "/index.jsp";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String raw = request.getParameter("units");
        request.setAttribute("units", raw == null ? "" : raw.trim());

        try {
            request.setAttribute("bill", BillCalculator.calculate(parseUnits(raw)));
        } catch (IllegalArgumentException invalid) {
            request.setAttribute("error", invalid.getMessage());
        }

        request.getRequestDispatcher(VIEW).forward(request, response);
    }

    /** The form is submitted with POST, so a direct hit on /calculate goes back to the form. */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        response.sendRedirect(request.getContextPath() + "/");
    }

    /**
     * Turns the submitted text into a consumption figure.
     *
     * @throws IllegalArgumentException with a message meant for the user
     */
    private static BigDecimal parseUnits(String raw) {
        String value = raw == null ? "" : raw.trim().replace(",", "");
        if (value.isEmpty()) {
            throw new IllegalArgumentException("Please enter the number of units consumed.");
        }

        BigDecimal units;
        try {
            units = new BigDecimal(value);
        } catch (NumberFormatException notANumber) {
            throw new IllegalArgumentException("\"" + raw.trim() + "\" is not a number. Try something like 275.");
        }

        if (units.signum() < 0) {
            throw new IllegalArgumentException("Units consumed cannot be negative.");
        }
        if (units.compareTo(MAX_UNITS) > 0) {
            throw new IllegalArgumentException("That is beyond a domestic connection. Enter up to 10,00,000 units.");
        }

        return units;
    }
}
