/* ------------------------------------------------------------------
   WT3 - Electricity Bill Calculator
   Progressive enhancement only: the bill itself is computed by the servlet.
------------------------------------------------------------------ */
(function () {
    "use strict";

    var STORAGE_KEY = "wt3-theme";
    var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

    /* ---------------------------- theme ---------------------------- */

    var toggle = document.querySelector("[data-theme-toggle]");
    if (toggle) {
        toggle.addEventListener("click", function () {
            var next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
            document.documentElement.setAttribute("data-theme", next);
            toggle.setAttribute("aria-label", next === "dark" ? "Switch to light theme" : "Switch to dark theme");
            try {
                localStorage.setItem(STORAGE_KEY, next);
            } catch (ignored) {
                /* private mode - the choice simply does not persist */
            }
        });
    }

    /* ---------------------------- focus ----------------------------
       The plain autofocus attribute makes the browser scroll the field into
       view, which pushes the header off the top of the page on load. */

    var autofocus = document.querySelector("[data-autofocus]");
    if (autofocus) {
        try {
            autofocus.focus({ preventScroll: true });
        } catch (ignored) {
            autofocus.focus();
        }
    }

    /* ------------------------- amount count-up ------------------------- */

    var amount = document.querySelector("[data-count]");
    if (amount) {
        var target = parseFloat(amount.getAttribute("data-count"));
        var format = new Intl.NumberFormat("en-IN", {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });

        if (reduceMotion || !isFinite(target) || target === 0) {
            amount.textContent = format.format(isFinite(target) ? target : 0);
        } else {
            var duration = 750;
            var start = null;

            var tick = function (now) {
                if (start === null) {
                    start = now;
                }
                var progress = Math.min((now - start) / duration, 1);
                var eased = 1 - Math.pow(1 - progress, 3);
                amount.textContent = format.format(target * eased);
                if (progress < 1) {
                    requestAnimationFrame(tick);
                }
            };

            amount.textContent = format.format(0);
            requestAnimationFrame(tick);
        }
    }

    /* ------------------ bring the result into view on phones ------------------ */

    var result = document.querySelector("[data-result]");
    if (result && window.matchMedia("(max-width: 959px)").matches) {
        result.scrollIntoView({
            behavior: reduceMotion ? "auto" : "smooth",
            block: "start"
        });
    }

    /* ---------------------------- print ---------------------------- */

    var print = document.querySelector("[data-print]");
    if (print) {
        print.addEventListener("click", function () {
            window.print();
        });
    }
})();
