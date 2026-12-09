"""
Step 3 - Experiment 1(ii): Duane-Hunt relation and Planck's constant.

Reads  data_excel/exp1_short_runs.xlsx  (one sheet per tube voltage)
Writes the points selected for each onset fit back into columns I and J of those
sheets, so Excel's own SLOPE/INTERCEPT formulas evaluate and lambda_min appears
on every sheet and on 'summary'.  Also writes CSV/text results and two figures.

Method, deliberately minimal:
  1. average the repeat runs point by point;
  2. background = mean of the first N_BACKGROUND points, which lie at wavelengths
     shorter than lambda_min where no bremsstrahlung can exist;
  3. net rate = mean - background;
  4. a point counts as real signal once its net rate carries at least
     ONSET_MIN_COUNTS counts in the dwell time dt (net rate > ONSET_MIN_COUNTS/dt);
     50 counts is about a 7-sigma Poisson detection, so this cannot fire on a
     background fluctuation;
  5. fit ONE straight line by ordinary least squares through the first
     ONSET_N_FIT such points.  Only the earliest points are used: the
     bremsstrahlung rises linearly just above the limit and then bends over, so
     the straight line is only valid at the onset;
  6. lambda_min = the x-intercept of that line, -c/m;
  7. Duane-Hunt: lambda_min = A/U, a straight line through the origin, so
     A = sum(x y) / sum(x x) with x = 1/U, and h = A e / c.
"""
import csv
import sys
from math import sqrt
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import plotstyle
from constants import (C_LIGHT, E_CHARGE, H_PLANCK, HC_OVER_E, N_BACKGROUND,
                       ONSET_MIN_COUNTS, ONSET_N_FIT, ONSET_N_FIT_BY_VOLTAGE,
                       ONSET_OVERRIDE)
from excel_io import XL, ROOT, count_runs, label_value, lambdas, open_wb, read_spectra

RESULTS = ROOT / "analysis" / "results"
PLOTS = ROOT / "analysis" / "plots"


def ols(xs, ys):
    """Ordinary least squares straight line y = m x + c."""
    n = len(xs)
    sx, sy = sum(xs), sum(ys)
    sxx = sum(x * x for x in xs)
    sxy = sum(x * y for x, y in zip(xs, ys))
    den = n * sxx - sx * sx
    m = (n * sxy - sx * sy) / den
    c = (sy - m * sx) / n
    return m, c


def ols_with_errors(xs, ys):
    """Straight line y = m x + c, with the standard fit uncertainties.

    s^2   = sum(residual^2) / (N - 2)            residual variance
    var(m) = s^2 / Sxx
    var(c) = s^2 (1/N + xbar^2 / Sxx)
    cov    = - s^2 xbar / Sxx
    """
    n = len(xs)
    m, c = ols(xs, ys)
    xbar = sum(xs) / n
    sxx = sum((x - xbar) ** 2 for x in xs)
    s2 = sum((y - m * x - c) ** 2 for x, y in zip(xs, ys)) / (n - 2)
    return m, c, s2 / sxx, s2 * (1.0 / n + xbar * xbar / sxx), -s2 * xbar / sxx


def onset_fit(lam, net, dt, n_fit=ONSET_N_FIT, min_counts=ONSET_MIN_COUNTS,
              min_fit_lam=None):
    """Select the onset points, fit the straight line, and propagate the fit error.

    lambda_min = -c/m, so with  d(lam)/dc = -1/m  and  d(lam)/dm = c/m^2,

        var(lam_min) = var(c)/m^2 + c^2 var(m)/m^4 - 2 c cov(m,c) / m^3
    """
    threshold = min_counts / dt
    first = next((i for i, v in enumerate(net)
                  if v > threshold and (min_fit_lam is None or lam[i] >= min_fit_lam)), None)
    if first is None:
        return None
    idx = list(range(first, min(first + n_fit, len(net))))
    xs = [lam[i] for i in idx]
    ys = [net[i] for i in idx]
    m, c, var_m, var_c, cov = ols_with_errors(xs, ys)
    var_lam = var_c / m ** 2 + c * c * var_m / m ** 4 - 2 * c * cov / m ** 3
    return {"idx": idx, "slope": m, "intercept": c, "lambda_min": -c / m,
            "lambda_min_err": sqrt(max(var_lam, 0.0)), "threshold": threshold}


def through_origin(xs, ys, dys=None):
    """A = sum(x y) / sum(x^2); the fit Duane-Hunt requires, forced through the origin.

    The ten voltages are weighted equally on purpose, for the same reason the four
    foils are in step 4: each dy_i is the fit error of one onset extrapolation, which
    measures how tightly five to seven points define a line and not whether that line
    reaches the true limit.  Weighting by it would let whichever onset happened to be
    best defined dominate A.

    Two uncertainties are returned.

      dA_prop     propagates the per-point dy_i through the unweighted estimator,
                  dA = sqrt( sum (x_i dy_i)^2 ) / sum x^2.
      dA_scatter  comes from the observed scatter of the ten points about the fitted
                  line, dA^2 = s^2 / sum x^2 with s^2 = sum r_i^2 / (N - 1).

    dA_scatter exceeds dA_prop by a factor of six here, i.e. chi^2 per degree of
    freedom of about 36, so the per-point errors demonstrably do not account for the
    spread.  dA_scatter is the figure quoted; this is the standard treatment of a fit
    whose chi^2 is far larger than its degrees of freedom.
    """
    sxx = sum(x * x for x in xs)
    A = sum(x * y for x, y in zip(xs, ys)) / sxx
    if dys is None:
        return A, None, None
    dA_prop = sqrt(sum((x * dy) ** 2 for x, dy in zip(xs, dys))) / sxx
    resid = [y - A * x for x, y in zip(xs, ys)]
    s2 = sum(r * r for r in resid) / (len(xs) - 1)
    return A, sqrt(s2 / sxx), dA_prop


def main():
    wb = open_wb("exp1_short_runs.xlsx")
    voltage_sheets = [s for s in wb.sheetnames if s.endswith("kV")]
    rows = []

    for name in voltage_sheets:
        ws = wb[name]
        n_runs = count_runs(ws)
        beta, runs, mean = read_spectra(ws, n_runs)
        lam = lambdas(beta)
        U = label_value(ws, "U / kV")
        dt = label_value(ws, "dt / s per angular step")
        # per-voltage override where the scan range forces one; see constants.py
        ov = ONSET_OVERRIDE.get(int(U), {})
        n_bg = ov.get("n_bg", N_BACKGROUND)
        bg = sum(mean[:n_bg]) / n_bg
        net = [v - bg for v in mean]

        n_fit = ONSET_N_FIT_BY_VOLTAGE.get(int(U), ONSET_N_FIT)
        fit = onset_fit(lam, net, dt, n_fit=n_fit, min_fit_lam=ov.get("min_fit_lam"))
        if fit is None:
            print("%s: no point passed the detection threshold - skipped" % name)
            continue

        # write the fitted points into columns I and J so Excel can redo the regression
        for k, i in enumerate(fit["idx"]):
            ws.cell(row=2 + k, column=9, value=round(lam[i], 4))
            ws.cell(row=2 + k, column=10, value=round(net[i], 4))

        theory = HC_OVER_E / U
        rows.append({
            "U_kV": U, "dt_s": dt, "n_runs": n_runs,
            "background_per_s": round(bg, 3),
            "n_background_points": n_bg,
            "threshold_per_s": round(fit["threshold"], 3),
            "n_points_fitted": len(fit["idx"]),
            "lambda_first_fitted_pm": round(lam[fit["idx"][0]], 2),
            "lambda_last_fitted_pm": round(lam[fit["idx"][-1]], 2),
            "slope_per_s_pm": round(fit["slope"], 4),
            "intercept_per_s": round(fit["intercept"], 4),
            "lambda_min_pm": round(fit["lambda_min"], 3),
            "lambda_min_err_pm": round(fit["lambda_min_err"], 3),
            "_lambda_min_err_exact": fit["lambda_min_err"],
            "lambda_min_theory_pm": round(theory, 3),
            "deviation_percent": round(100 * (fit["lambda_min"] - theory) / theory, 2),
            "_lam": lam, "_net": net, "_fit": fit,
        })

    wb.save(XL / "exp1_short_runs.xlsx")

    xs = [1.0 / r["U_kV"] for r in rows]
    ys = [r["lambda_min_pm"] for r in rows]
    dys = [r["_lambda_min_err_exact"] for r in rows]
    A, dA, dA_prop = through_origin(xs, ys, dys)
    h = A * 1e-9 * E_CHARGE / C_LIGHT
    dh = dA * 1e-9 * E_CHARGE / C_LIGHT
    dh_prop = dA_prop * 1e-9 * E_CHARGE / C_LIGHT
    chi2_red = (dA / dA_prop) ** 2
    m_free, c_free = ols(xs, ys)

    # the weighted estimator, carried only as a sensitivity on the choice of fit
    wsum = sum(x * x / (dy * dy) for x, dy in zip(xs, dys))
    A_w = sum(x * y / (dy * dy) for x, y, dy in zip(xs, ys, dys)) / wsum
    h_w = A_w * 1e-9 * E_CHARGE / C_LIGHT

    print("%-7s %-6s %-13s %-9s %-9s %-10s %s"
          % ("U/kV", "dt/s", "fit range/pm", "lam_min", "fit err", "theory", "dev/%"))
    for r in rows:
        print("%-7.0f %-6.0f %-13s %-9.2f %-9.2f %-10.2f %+.1f"
              % (r["U_kV"], r["dt_s"],
                 "%.1f-%.1f" % (r["lambda_first_fitted_pm"], r["lambda_last_fitted_pm"]),
                 r["lambda_min_pm"], r["lambda_min_err_pm"],
                 r["lambda_min_theory_pm"], r["deviation_percent"]))
    print("\nDuane-Hunt, unweighted line through the origin:")
    print("  A  = %.1f +- %.1f pm kV      (hc/e = %.1f pm kV)" % (A, dA, HC_OVER_E))
    print("     from the scatter of the ten points; the per-point fit errors alone")
    print("     would give +- %.1f pm kV, i.e. chi2/dof = %.0f" % (dA_prop, chi2_red))
    print("  h  = (%.4f +- %.4f)e-34 J s   (defined %.4f, %+.2f %%, %.1f sigma)"
          % (h / 1e-34, dh / 1e-34, H_PLANCK / 1e-34,
             100 * (h - H_PLANCK) / H_PLANCK, abs(h - H_PLANCK) / dh))
    print("     per-point error only: +- %.4f e-34  (%.1f sigma)"
          % (dh_prop / 1e-34, abs(h - H_PLANCK) / dh_prop))
    print("  weighted estimator:  A = %.1f pm kV, h = %.4f e-34  (%+.2f %%)"
          % (A_w, h_w / 1e-34, 100 * (h_w - H_PLANCK) / H_PLANCK))
    print("  unconstrained check: slope = %.1f pm kV, intercept = %+.2f pm" % (m_free, c_free))

    with open(RESULTS / "exp1_duane_hunt.csv", "w", newline="") as fh:
        fields = [k for k in rows[0] if not k.startswith("_")]
        w = csv.DictWriter(fh, fieldnames=fields, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)

    with open(RESULTS / "exp1_duane_hunt_summary.txt", "w") as fh:
        fh.write("Experiment 1(ii) - Duane-Hunt relation and Planck's constant\n\n")
        fh.write("Onset fit rule: background = mean of the first %d points; a point is real\n"
                 "signal once its net rate carries %d counts in the dwell time; the first %d\n"
                 "such points are fitted by ordinary least squares; lambda_min is the\n"
                 "x-intercept of that line.\n\n" % (N_BACKGROUND, ONSET_MIN_COUNTS, ONSET_N_FIT))
        fh.write("Uncertainty in lambda_min is the fit error of that straight line, propagated\n"
                 "from var(m), var(c) and cov(m,c) through lambda_min = -c/m.\n\n")
        fh.write("The Duane-Hunt line is UNWEIGHTED and forced through the origin. Its quoted\n"
                 "uncertainty comes from the scatter of the ten points about it, not from the\n"
                 "per-point fit errors, which account for only 1/36 of that scatter.\n\n")
        fh.write("%-7s %-6s %-16s %-11s %-9s\n"
                 % ("U/kV", "dt/s", "lam_min/pm", "theory/pm", "dev/%"))
        for r in rows:
            fh.write("%-7.0f %-6.0f %-16s %-11.2f %+.1f\n"
                     % (r["U_kV"], r["dt_s"],
                        "%.2f +- %.2f" % (r["lambda_min_pm"], r["lambda_min_err_pm"]),
                        r["lambda_min_theory_pm"], r["deviation_percent"]))
        fh.write("\nA (through origin) = %.1f +- %.1f pm kV      hc/e = %.1f pm kV\n"
                 % (A, dA, HC_OVER_E))
        fh.write("   scatter-based error (quoted); the per-point fit errors alone would\n"
                 "   give +- %.1f pm kV, i.e. chi2/dof = %.0f\n" % (dA_prop, chi2_red))
        fh.write("h                  = (%.4f +- %.4f)e-34 J s\n" % (h / 1e-34, dh / 1e-34))
        fh.write("h (SI, exact)      = %.4f e-34 J s\n" % (H_PLANCK / 1e-34))
        fh.write("deviation          = %+.2f %%   (%.1f sigma)\n"
                 % (100 * (h - H_PLANCK) / H_PLANCK, abs(h - H_PLANCK) / dh))
        fh.write("   per-point error only: +- %.4f e-34, %.1f sigma\n"
                 % (dh_prop / 1e-34, abs(h - H_PLANCK) / dh_prop))
        fh.write("weighted estimator : A = %.1f pm kV, h = %.4f e-34 (%+.2f %%)\n\n"
                 % (A_w, h_w / 1e-34, 100 * (h_w - H_PLANCK) / H_PLANCK))
        fh.write("unconstrained check: slope = %.1f pm kV, intercept = %+.2f pm\n"
                 % (m_free, c_free))
        fh.write("(Duane-Hunt requires the line through the origin; a non-zero intercept\n"
                 " indicates a systematic offset in lambda_min.)\n\n")
        fh.write("Method sensitivity - h / 1e-34 J s for other choices of the same rule:\n")
        fh.write("%-14s" % "min counts" + "".join("%-12s" % ("N=%d" % n) for n in (4, 5, 6)) + "\n")
        for mc in (30, 50, 80, 120):
            cells = []
            for nf in (4, 5, 6):
                xs2, ys2 = [], []
                for r in rows:
                    f2 = onset_fit(r["_lam"], r["_net"], r["dt_s"], n_fit=nf, min_counts=mc,
                                   min_fit_lam=ONSET_OVERRIDE.get(int(r["U_kV"]), {}).get("min_fit_lam"))
                    if f2:
                        xs2.append(1.0 / r["U_kV"])
                        ys2.append(f2["lambda_min"])
                A2 = through_origin(xs2, ys2)[0]
                cells.append("%-12.3f" % (A2 * 1e-9 * E_CHARGE / C_LIGHT / 1e-34))
            fh.write("%-14d" % mc + "".join(cells) + "\n")

    # ---------------- figure 1: the ten onset fits as small multiples
    plotstyle.use()
    import matplotlib.pyplot as plt
    # 4 columns rather than 5: the figure is reproduced at ~18 cm in the report, so
    # wider panels and larger type are needed for the labels to stay legible in print.
    ncol = 4
    nrow = (len(rows) + ncol - 1) // ncol
    plt.rcParams.update({"font.size": 11, "axes.titlesize": 12, "axes.labelsize": 12,
                         "xtick.labelsize": 10, "ytick.labelsize": 10, "legend.fontsize": 10})
    fig, axes = plt.subplots(nrow, ncol, figsize=(10.2, 2.55 * nrow))
    for ax, r in zip(axes.ravel(), rows):
        lam, net, fit = r["_lam"], r["_net"], r["_fit"]
        hi = fit["idx"][-1] + 6
        lo = max(0, fit["idx"][0] - 5)
        ax.plot(lam[lo:hi], net[lo:hi], marker="o", ms=3, lw=1.0,
                color=plotstyle.DATA, label="net rate")
        fx = [lam[i] for i in fit["idx"]]
        fy = [net[i] for i in fit["idx"]]
        ax.plot(fx, fy, marker="s", ms=5, ls="none", color=plotstyle.FIT,
                mec=plotstyle.SURFACE, mew=0.6, label="fitted points")
        x0, x1 = r["lambda_min_pm"], fx[-1] + 0.5
        ax.plot([x0, x1], [0, fit["slope"] * x1 + fit["intercept"]],
                color=plotstyle.FIT, lw=1.2, ls="--", label="onset line")
        ax.axhline(0, color=plotstyle.MUTED, lw=0.6)
        ax.plot([x0], [0], marker="v", ms=6, color=plotstyle.FIT,
                mec=plotstyle.SURFACE, mew=0.6, clip_on=False, zorder=6)
        ax.annotate(r"$\lambda_{min}$=%.1f" % x0, (x0, 0), textcoords="offset points",
                    xytext=(6, 14), fontsize=10, color=plotstyle.INK_2)
        ax.set_title("%.0f kV  (theory %.1f pm)" % (r["U_kV"], r["lambda_min_theory_pm"]))
        ax.set_ylim(bottom=-0.08 * max(fy))
    for ax in axes.ravel()[len(rows):]:
        ax.axis("off")
    # label the x axis on the lowest USED panel of each column, not just the last row,
    # because the final row may be partly empty
    for col in range(ncol):
        used = [r for r in range(nrow) if r * ncol + col < len(rows)]
        if used:
            axes[used[-1], col].set_xlabel(r"$\lambda$ / pm")
    for ax in axes[:, 0]:
        ax.set_ylabel(r"net rate / s$^{-1}$")
    axes.ravel()[0].legend(loc="upper left")
    fig.suptitle("Bremsstrahlung onset: one least-squares line through the points above "
                 "the detection threshold at each voltage", y=1.0, fontsize=13)
    fig.tight_layout()
    plotstyle.finish(fig, PLOTS / "exp1_onset_fits.png")
    plotstyle.use()          # restore the shared sizes for the next figure

    # ---------------- figure 2: all ten onsets overlaid
    # Tube voltage is an ordered magnitude, not an identity, so the curves are
    # coloured with a single-hue sequential ramp and a colour bar rather than ten
    # categorical hues.
    import matplotlib as mpl
    import numpy as np
    fig, ax = plt.subplots(figsize=(7.4, 4.4))
    # truncate the ramp: the palest end of Blues is invisible on the page, so the
    # scale runs over the upper 65 per cent of the hue only
    base = plt.get_cmap("Blues")
    cmap = mpl.colors.LinearSegmentedColormap.from_list(
        "Blues_hi", base(np.linspace(0.33, 1.0, 256)))
    norm = mpl.colors.Normalize(vmin=min(r["U_kV"] for r in rows),
                                vmax=max(r["U_kV"] for r in rows))
    for r in rows:
        colour = cmap(norm(r["U_kV"]))
        lam, net = r["_lam"], r["_net"]
        ax.plot(lam, net, lw=1.3, color=colour)
        ax.plot([r["lambda_min_pm"]], [0], marker="v", ms=5, color=colour,
                mec=plotstyle.SURFACE, mew=0.5, clip_on=False, zorder=5)
    ax.axhline(0, color=plotstyle.MUTED, lw=0.6)
    ax.set_xlabel(r"$\lambda$ / pm")
    ax.set_ylabel(r"net counting rate / s$^{-1}$")
    ax.set_xlim(30, 80)
    ax.set_ylim(bottom=-20)
    ax.set_title("Bremsstrahlung onset at all ten tube voltages, overlaid")
    cb = fig.colorbar(mpl.cm.ScalarMappable(norm=norm, cmap=cmap), ax=ax, pad=0.015)
    cb.set_label("tube voltage $U$ / kV")
    cb.set_ticks([r["U_kV"] for r in rows])
    cb.ax.set_yticklabels(["%.0f" % r["U_kV"] for r in rows], fontsize=7.5)
    cb.outline.set_edgecolor(plotstyle.MUTED)
    ax.annotate("triangles mark $\\lambda_{min}$", xy=(0.02, 0.93), xycoords="axes fraction",
                fontsize=8.5, color=plotstyle.INK_2)
    plotstyle.finish(fig, PLOTS / "exp1_onset_overlay.png")

    # ---------------- figure 3: the Duane-Hunt plot
    fig, ax = plt.subplots(figsize=(5.6, 4.0))
    xs_pl = [0] + sorted(xs)
    ax.plot(xs_pl, [A * x for x in xs_pl], color=plotstyle.FIT, lw=1.3, ls="--",
            label=r"fit through origin, $A$ = %.0f pm kV" % A)
    ax.plot(xs_pl, [HC_OVER_E * x for x in xs_pl], color=plotstyle.MUTED, lw=1.0, ls=":",
            label=r"$hc/e$ = %.0f pm kV (exact)" % HC_OVER_E)
    ax.errorbar(xs, ys, yerr=dys, fmt="o", ms=5.5, color=plotstyle.DATA,
                mec=plotstyle.SURFACE, mew=0.6, ecolor=plotstyle.DATA,
                elinewidth=1.0, capsize=2.5, label="measured $\\lambda_{min}$")
    for x, y, r in zip(xs, ys, rows):
        ax.annotate("%.0f" % r["U_kV"], (x, y), textcoords="offset points",
                    xytext=(5, -8), fontsize=7, color=plotstyle.INK_2)
    ax.set_xlim(0, max(xs) * 1.08)
    ax.set_ylim(0, max(ys) * 1.1)
    ax.set_xlabel(r"$1/U$ / kV$^{-1}$")
    ax.set_ylabel(r"$\lambda_{min}$ / pm")
    ax.set_title("Duane-Hunt relation\n$h$ = %.3f$\\times$10$^{-34}$ J s  (%+.2f %% vs the defined value)"
                 % (h / 1e-34, 100 * (h - H_PLANCK) / H_PLANCK))
    ax.legend(loc="upper left")
    plotstyle.finish(fig, PLOTS / "exp1_duane_hunt.png")

    for p in ("exp1_onset_fits.png", "exp1_onset_overlay.png", "exp1_duane_hunt.png"):
        print("wrote %s" % (PLOTS / p).relative_to(ROOT))
    print("wrote %s" % (RESULTS / 'exp1_duane_hunt.csv').relative_to(ROOT))
    print("wrote %s" % (RESULTS / 'exp1_duane_hunt_summary.txt').relative_to(ROOT))
    print("updated columns I/J on every voltage sheet in data_excel/exp1_short_runs.xlsx")


if __name__ == "__main__":
    main()
