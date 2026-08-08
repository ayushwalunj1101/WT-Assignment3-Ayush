# WT3 — Electricity Bill Calculator

A responsive web application that calculates an electricity bill from the units
consumed, using a **Java Servlet** for the computation and **JSP** for the view.

---

## Tariff

| Slab | Units | Rate |
|------|-------|------|
| First 50 units | 1 – 50 | ₹3.50 / unit |
| Next 100 units | 51 – 150 | ₹4.00 / unit |
| Next 100 units | 151 – 250 | ₹5.20 / unit |
| Above 250 units | 251 and above | ₹6.50 / unit |

Slabs are charged **progressively** — only the units that fall inside a slab are
billed at that slab's rate.

### Worked example — 300 units

```
 50 × 3.50 =  175.00
100 × 4.00 =  400.00
100 × 5.20 =  520.00
 50 × 6.50 =  325.00
             --------
Total       ₹1,420.00      (average ₹4.73 per unit)
```

Other checkpoints: 40 units → ₹140.00 · 50 → ₹175.00 · 150 → ₹575.00 ·
250 → ₹1,095.00 · 500 → ₹2,720.00

---

## Features

- **Server-side calculation** — the arithmetic lives in the servlet, not in the browser.
- **Slab-wise breakdown** — a table plus a stacked bar showing how the consumption
  spread across the four slabs.
- **Responsive** — single column on phones, two-column layout from 960px up; the
  page never scrolls sideways.
- **Light & dark themes** — follows the OS preference, with a toggle that remembers
  your choice.
- **Printable** — "Print bill" produces a clean, ink-friendly page.
- **Validated input** — friendly messages for blank, non-numeric, negative and
  absurdly large values.
- **Exact money maths** — `BigDecimal` throughout, rounded half-up to paise.

---

## Screenshots

All images live in [`screenshots/`](screenshots) and were captured from the running
application on Tomcat 9.

![Desktop, light theme, 300 units](screenshots/02-desktop-light-result.png)

| File | View |
|------|------|
| `01-desktop-light-empty.png` | Desktop, light — before any calculation |
| `02-desktop-light-result.png` | Desktop, light — 300 units billed |
| `03-desktop-dark-result.png` | Desktop, dark — 300 units billed |
| `04-mobile-light-result.png` | Mobile (390px), light — 300 units billed |
| `05-mobile-dark-result.png` | Mobile (390px), dark — 300 units billed |
| `06-mobile-light-empty.png` | Mobile (390px), light — empty state |
| `07-desktop-light-validation-error.png` | Server-side validation message |

---

## Project structure

```
WT3/
├── pom.xml
├── README.md
├── screenshots/                          UI captures (see above)
└── src/main/
    ├── java/com/wt3/billing/
    │   ├── Tariff.java                   the rate card (enum, single source of truth)
    │   ├── BillCalculator.java           applies the slabs to a consumption figure
    │   ├── Bill.java                     total, average rate, slab lines
    │   ├── BillLine.java                 one slab: units billed + amount
    │   ├── Money.java                    Indian-format number rendering
    │   └── ElectricityBillServlet.java   POST /calculate
    └── webapp/
        ├── index.jsp                     form, tariff card and result
        ├── WEB-INF/web.xml
        └── assets/
            ├── css/style.css
            └── js/app.js                 theme toggle, count-up, print
```

### Request flow

```
index.jsp  --POST units-->  /calculate  -->  BillCalculator  -->  forward  -->  index.jsp
                          (ElectricityBillServlet)                            (renders bill)
```

The servlet forwards back to `index.jsp` with a `bill` request attribute, so the
form and the result share one page. On error it forwards back with an `error`
attribute instead and re-fills the field with what you typed.

---

## Running it

Any of the three routes below works. **Java 11 or newer is required.**

### 1. Maven + embedded Jetty (quickest — no Tomcat install)

```bash
cd WT3
mvn jetty:run
```

Open <http://localhost:8080/WT3>. Stop with `Ctrl+C`.

### 2. Build a WAR and drop it into Tomcat 9

```bash
cd WT3
mvn clean package
```

Copy `target/WT3.war` into `<tomcat>/webapps/`, start Tomcat
(`bin\startup.bat` on Windows) and open <http://localhost:8080/WT3>.

### 3. Eclipse — Dynamic Web Project

1. **File → New → Dynamic Web Project**, name it `WT3`, target runtime Tomcat 9.
2. Copy `src/main/java/com` into the project's `src` (or `src/main/java`) folder.
3. Copy everything inside `src/main/webapp` into `WebContent` (or `src/main/webapp`).
4. Right-click the project → **Run As → Run on Server**.

> IntelliJ IDEA and NetBeans open `pom.xml` directly as a Maven web project.

### Using Tomcat 10 or 11?

Tomcat 10+ moved the servlet API from `javax.*` to `jakarta.*`. Two changes:

1. In `ElectricityBillServlet.java`, replace the four `javax.servlet` imports with
   `jakarta.servlet` equivalents.
2. In `pom.xml`, swap the dependency for:

   ```xml
   <dependency>
       <groupId>jakarta.servlet</groupId>
       <artifactId>jakarta.servlet-api</artifactId>
       <version>6.0.0</version>
       <scope>provided</scope>
   </dependency>
   ```

Nothing else in the project needs to change. (`mvn jetty:run` uses Jetty 9, which
is `javax`-based, so leave it on `javax` if you want that shortcut to keep working.)

---

## Notes

- The servlet is mapped with `@WebServlet("/calculate")`. If your container has
  annotation scanning turned off, uncomment the equivalent `<servlet-mapping>` in
  `WEB-INF/web.xml` and delete the annotation.
- Rates live only in `Tariff.java` — edit that enum and both the tariff card and
  the calculation follow.
- JavaScript is purely decorative: with it disabled the form still submits and the
  bill still renders.
