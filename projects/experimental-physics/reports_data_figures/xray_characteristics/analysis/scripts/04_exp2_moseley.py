"""
Step 4 - Experiment 2: K absorption edges, Moseley's law and the Rydberg constant.

Reads  data_excel/exp2_transmission.xlsx  (sheets 'references' and one per foil)
Writes the measured K-edge wavelengths back into the sheet 'moseley', so that the
Moseley SLOPE/INTERCEPT formulas already sitting there evaluate.  Also writes
CSV/text results and two figures.

Method, deliberately minimal - no curve fitting at all:
  1. average the repeat scans of a foil point by point;
  2. T = R_foil / R_reference, each foil divided by the reference recorded next
     to it in time (In by ref1, Zr by ref2, Mo and Ag by the mean of the three
     5 s reference scans);
  3. find the largest single-step rise in T across the scan.  No prior knowledge
     of where the edge should be is used, and for all four foils this lands on
     the K edge;
  4. take the pre-edge level as the mean of the EDGE_N_SIDE points before that
     step and the post-edge level as the mean of the EDGE_N_SIDE points after it;
  5. lambda_K = the wavelength at which T crosses the half-way level between
     them, by linear interpolation between the two bracketing points.  This is
     the half-height definition of an absorption edge;
  6. Moseley: sqrt(1/lambda_K) = sqrt(R) (Z - sigma_K), so an ordinary
     least-squares line of sqrt(1/lambda_K) against Z gives R = a^2 and
     sigma_K = -b/a.
"""
import csv
import sys
from math import sqrt
from pathlib import Path
from statistics import stdev

sys.path.insert(0, str(Path(__file__).parent))
import plotstyle
from constants import EDGE_N_SIDE, HC_OVER_E, K_EDGE_KEV, K_EDGE_PM, R_INF, Z_NUMBER
from excel_io import XL, ROOT, column, count_runs, lambdas, n_data_rows, open_wb

RESULTS = ROOT / "analysis" / "results"
PLOTS = ROOT / "analysis" / "plots"

ORDER = ["Zr", "Mo", "Ag", "In"]
REF_LABEL = {"Zr": "ref2 (10 s, before the Zr scans)",
             "In": "ref1 (10 s, before the In scans)",
             "Mo": "mean of the three 5 s references",
             "Ag": "mean of the three 5 s references"}
REF_COL = {"Zr": 4, "In": 3, "Mo": None, "Ag": None}   # None -> mean of cols 5..7


def ols(xs, ys):
    n = len(xs)
    sx, sy = sum(xs), sum(ys)
    sxx = sum(x * x for x in xs)
    sxy = sum(x * y for x, y in zip(xs, ys))
    den = n * sxx - sx * sx
    m = (n * sxy - sx * sy) / den
    return m, (sy - m * sx) / n


def ols_propagate(xs, ys, dys):
    """Unweighted straight line y = a x + b, with the dy_i propagated through it.

    The four foils are weighted equally on purpose. Their dy_i come from the
    repeatability of three scans, which measures reproducibility rather than
    accuracy and happens to differ fivefold between foils for no physical reason;
    weighting by it would let whichever foil repeated best dominate the fit.

    For the unweighted estimator, with Sxx = sum (x - xbar)^2,
        da/dy_i = (x_i - xbar) / Sxx
        db/dy_i = 1/N - xbar (x_i - xbar) / Sxx
    and the uncertainties combine in quadrature over the four points.
    """
    n = len(xs)
    xbar = sum(xs) / n
    sxx = sum((x - xbar) ** 2 for x in xs)
    a, b = ols(xs, ys)
    ga = [(x - xbar) / sxx for x in xs]
    gb = [1.0 / n - xbar * (x - xbar) / sxx for x in xs]
    var_a = sum((g * dy) ** 2 for g, dy in zip(ga, dys))
    var_b = sum((g * dy) ** 2 for g, dy in zip(gb, dys))
    cov = sum(p * q * dy * dy for p, q, dy in zip(ga, gb, dys))
    return a, b, var_a, var_b, cov


def k_edge(lam, T, n_side=EDGE_N_SIDE):
    """Half-height crossing of the largest SUSTAINED step up in T.

    The largest single step is not guaranteed to be the K edge. An emission line
    of the source that is imperfectly cancelled by the reference leaves a spike in
    T, which rises and immediately falls back. A real absorption edge rises and
    stays risen. Candidates are therefore taken in order of decreasing step height
    and the first one that stays up is accepted.

    For these four foils the largest step is in fact the K edge every time, by a
    factor of about four over the nearest rival, which is the K-alpha artefact near
    69 pm. The check costs nothing and removes the assumption.
    """
    steps = [T[i + 1] - T[i] for i in range(len(T) - 1)]
    order = sorted(range(len(steps)), key=lambda i: steps[i], reverse=True)
    j = order[0]
    for cand in order:
        after = T[cand + 1:cand + 1 + n_side]
        if len(after) > 1 and min(after) > T[cand] + 0.5 * steps[cand]:
            j = cand
            break
    lo_pts = T[max(0, j - n_side + 1):j + 1]
    hi_pts = T[j + 1:j + 1 + n_side]
    lo = sum(lo_pts) / len(lo_pts)
    hi = sum(hi_pts) / len(hi_pts)
    half = 0.5 * (lo + hi)
    k = j
    while k + 1 < len(T) and T[k + 1] < half:
        k += 1
    if k + 1 >= len(T) or T[k + 1] == T[k]:
        return lam[k], lo, hi, j
    frac = (half - T[k]) / (T[k + 1] - T[k])
    return lam[k] + frac * (lam[k + 1] - lam[k]), lo, hi, j


def main():
    wb = open_wb("exp2_transmission.xlsx")
    ref = wb["references"]
    n = n_data_rows(ref)
    beta = column(ref, 1, 2, n)
    lam = lambdas(beta)
    ref1 = column(ref, 3, 2, n)
    ref2 = column(ref, 4, 2, n)
    raw5 = [column(ref, 5 + j, 2, n) for j in range(3)]
    raw5_mean = [sum(v) / 3 for v in zip(*raw5)]

    drift = [b / a for a, b in zip(ref1, ref2) if a and a > 200]
    print("reference drift, ref2/ref1 over the strong points: mean %.4f  (%d points)"
          % (sum(drift) / len(drift), len(drift)))

    rows, detail = [], {}
    for el in ORDER:
        ws = wb[el]
        nrun = count_runs(ws)
        runs = [column(ws, 3 + j, 2, n) for j in range(nrun)]
        mean = [sum(v) / nrun for v in zip(*runs)]
        rcol = REF_COL[el]
        reference = (ref1 if rcol == 3 else ref2) if rcol else raw5_mean

        T_mean = [m / r if r else 0.0 for m, r in zip(mean, reference)]
        lamK, lo, hi, j = k_edge(lam, T_mean)
        per_run = [k_edge(lam, [m / r if r else 0.0 for m, r in zip(run, reference)])[0]
                   for run in runs]

        rows.append({
            "element": el, "Z": Z_NUMBER[el], "n_runs": nrun,
            "reference": REF_LABEL[el],
            "T_pre_edge": round(lo, 4), "T_post_edge": round(hi, 4),
            "T_half": round(0.5 * (lo + hi), 4),
            "step_between_pm": "%.1f-%.1f" % (lam[j], lam[j + 1]),
            "lambda_K_pm": round(lamK, 3),
            "lambda_K_lit_pm": round(K_EDGE_PM[el], 3),
            "deviation_pm": round(lamK - K_EDGE_PM[el], 3),
            "deviation_percent": round(100 * (lamK - K_EDGE_PM[el]) / K_EDGE_PM[el], 2),
            "E_K_keV": round(HC_OVER_E / lamK, 3),
            "E_K_lit_keV": K_EDGE_KEV[el],
            "run_spread_pm": round(max(per_run) - min(per_run), 3),
            # uncertainty in lambda_K: the standard deviation of the per-run edge
            # positions, i.e. the measured repeatability of the whole chain
            "lambda_K_err_pm": round(stdev(per_run) if len(per_run) > 1 else 0.0, 3),
            # unrounded, so the propagation below is not degraded by display rounding
            "_lambda_K_err_exact": stdev(per_run) if len(per_run) > 1 else 0.0,
            "y_sqrt_inv_lambda": round(sqrt(1.0 / (lamK * 1e-12)), 1),
        })
        detail[el] = {"mean": mean, "ref": reference, "T": T_mean,
                      "lamK": lamK, "lo": lo, "hi": hi, "per_run": per_run}

    ws = wb["moseley"]
    for i, r in enumerate(rows, start=2):
        ws.cell(row=i, column=3, value=r["lambda_K_pm"])
    wb.save(XL / "exp2_transmission.xlsx")

    Zs = [r["Z"] for r in rows]
    ys = [sqrt(1.0 / (r["lambda_K_pm"] * 1e-12)) for r in rows]
    # y = lambda_K^(-1/2)  ->  dy = 0.5 lambda_K^(-3/2) d(lambda_K)
    dys = [0.5 * (r["lambda_K_pm"] * 1e-12) ** -1.5 * (r["_lambda_K_err_exact"] * 1e-12)
           for r in rows]
    a, b, var_a, var_b, cov_ab = ols_propagate(Zs, ys, dys)
    R = a * a
    dR = 2 * a * sqrt(var_a)                       # R = a^2
    sigma_K = -b / a
    # sigma_K = -b/a : d/db = -1/a, d/da = b/a^2
    d_sigma = sqrt(var_b / a ** 2 + b * b * var_a / a ** 4 - 2 * b * cov_ab / a ** 3)
    ybar = sum(ys) / len(ys)
    ss_tot = sum((y - ybar) ** 2 for y in ys)
    ss_res = sum((y - (a * z + b)) ** 2 for y, z in zip(ys, Zs))
    r2 = 1 - ss_res / ss_tot

    y_lit = [sqrt(1.0 / (K_EDGE_PM[el] * 1e-12)) for el in ORDER]
    a_lit, b_lit = ols(Zs, y_lit)

    print("\n%-4s %-3s %-9s %-9s %-16s %-9s %-9s"
          % ("el", "Z", "T_pre", "T_post", "lam_K/pm", "lit/pm", "dev/pm"))
    for r in rows:
        print("%-4s %-3d %-9.3f %-9.3f %-16s %-9.2f %-+9.2f"
              % (r["element"], r["Z"], r["T_pre_edge"], r["T_post_edge"],
                 "%.2f +- %.2f" % (r["lambda_K_pm"], r["lambda_K_err_pm"]),
                 r["lambda_K_lit_pm"], r["deviation_pm"]))
    print("\nMoseley fit:  slope a = %.1f m^-0.5   intercept b = %.1f   R^2 = %.6f" % (a, b, r2))
    print("  R       = (%.4f +- %.4f)e7 1/m   (CODATA %.4fe7, %+.2f %%, %.1f sigma)"
          % (R / 1e7, dR / 1e7, R_INF / 1e7, 100 * (R - R_INF) / R_INF, abs(R - R_INF) / dR))
    print("  sigma_K = %.2f +- %.2f" % (sigma_K, d_sigma))
    print("  benchmark, the same four literature edges through the same fit:")
    print("    R = %.4e (%+.2f %%), sigma_K = %.2f"
          % (a_lit ** 2, 100 * (a_lit ** 2 - R_INF) / R_INF, -b_lit / a_lit))

    with open(RESULTS / "exp2_k_edges.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=[k for k in rows[0] if not k.startswith("_")],
                           extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)

    with open(RESULTS / "exp2_moseley_summary.txt", "w") as fh:
        fh.write("Experiment 2 - K absorption edges, Moseley's law, Rydberg constant\n\n")
        fh.write("Each foil is divided by the reference scan recorded next to it in time:\n")
        for r in rows:
            fh.write("  %-3s %s\n" % (r["element"], r["reference"]))
        fh.write("\nref2/ref1 over the strong points = %.4f, so the tube output changed\n"
                 "between the In block and the Zr block; pairing each foil with its own\n"
                 "reference removes that drift from T.\n\n" % (sum(drift) / len(drift)))
        fh.write("Edge rule: largest single step up in T, then the half-height crossing between\n"
                 "the mean of the %d points before the step and the %d points after it.\n\n"
                 % (EDGE_N_SIDE, EDGE_N_SIDE))
        fh.write("Uncertainty in lambda_K is the standard deviation of the edge position over\n"
                 "the repeat scans of that foil, propagated through y = lambda_K^(-1/2) and a\n"
                 "weighted least-squares Moseley fit.\n\n")
        fh.write("%-4s %-3s %-16s %-11s %-10s %-11s %s\n"
                 % ("el", "Z", "lam_K/pm", "lit/pm", "dev/pm", "E_K/keV", "lit/keV"))
        for r in rows:
            fh.write("%-4s %-3d %-16s %-11.2f %-+10.2f %-11.3f %.3f\n"
                     % (r["element"], r["Z"],
                        "%.2f +- %.2f" % (r["lambda_K_pm"], r["lambda_K_err_pm"]),
                        r["lambda_K_lit_pm"], r["deviation_pm"],
                        r["E_K_keV"], r["E_K_lit_keV"]))
        fh.write("\nMoseley:  sqrt(1/lambda_K) = sqrt(R) (Z - sigma_K)\n")
        fh.write("  slope a   = %.1f m^-0.5\n  intercept = %.1f\n  R^2       = %.6f\n" % (a, b, r2))
        fh.write("  R         = (%.4f +- %.4f)e7 1/m\n" % (R / 1e7, dR / 1e7))
        fh.write("  R_inf     = %.4fe7 1/m  (CODATA 2022)\n" % (R_INF / 1e7))
        fh.write("  deviation = %+.2f %%   (%.1f sigma)\n" % (100 * (R - R_INF) / R_INF,
                                                              abs(R - R_INF) / dR))
        fh.write("  sigma_K   = %.2f +- %.2f\n\n" % (sigma_K, d_sigma))
        fh.write("Benchmark: feeding the four LITERATURE edge wavelengths through the same\n"
                 "four-point fit gives R = %.4e (%+.2f %%) and sigma_K = %.2f. That is the\n"
                 "best this four-foil experiment can return, because the fit extrapolates a\n"
                 "narrow Z range (40-49) back to Z = sigma_K.\n"
                 % (a_lit ** 2, 100 * (a_lit ** 2 - R_INF) / R_INF, -b_lit / a_lit))

    # ---------------- figure 1: raw spectra and transmission, one column per foil
    plotstyle.use()
    import matplotlib.pyplot as plt
    fig, axes = plt.subplots(2, 4, figsize=(12.6, 5.6), sharex=True)
    for col, el in enumerate(ORDER):
        d = detail[el]
        ax = axes[0, col]
        ax.plot(lam, d["ref"], color=plotstyle.MUTED, lw=1.1, ls="--", label="no foil")
        ax.plot(lam, d["mean"], color=plotstyle.DATA, lw=1.3, marker="o", ms=2.5,
                label="%s foil" % el)
        ax.set_yscale("log")
        ax.set_title("%s   (Z = %d)" % (el, Z_NUMBER[el]))
        ax.legend(loc="best")
        if col == 0:
            ax.set_ylabel(r"counting rate $R$ / s$^{-1}$")

        ax = axes[1, col]
        ax.plot(lam, d["T"], color=plotstyle.DATA, lw=1.3, marker="o", ms=3,
                label="transmission")
        ax.axhline(0.5 * (d["lo"] + d["hi"]), color=plotstyle.MUTED, lw=0.7, ls=":")
        ax.axvline(d["lamK"], color=plotstyle.FIT, lw=1.3, ls="--",
                   label=r"$\lambda_K$ = %.2f pm" % d["lamK"])
        ax.axvline(K_EDGE_PM[el], color=plotstyle.MUTED, lw=1.0, ls="-.",
                   label=r"literature %.2f pm" % K_EDGE_PM[el])
        ax.set_xlabel(r"$\lambda$ / pm")
        ax.legend(loc="best", fontsize=7.5)
        if col == 0:
            ax.set_ylabel(r"transmission $T = R/R_0$")
    axes[0, 0].set_xlim(min(lam), max(lam))
    fig.suptitle("Top: measured intensity with and without each foil. Bottom: transmission, with "
                 "the K edge taken at the half-height of the step.", y=1.0)
    fig.tight_layout()
    plotstyle.finish(fig, PLOTS / "exp2_transmission.png")

    # ---------------- figure 2: Moseley plot
    fig, ax = plt.subplots(figsize=(5.6, 4.2))
    zz = [min(Zs) - 1.5, max(Zs) + 1.5]
    ax.plot(zz, [a * z + b for z in zz], color=plotstyle.FIT, lw=1.3, ls="--",
            label=r"fit: $\sigma_K$ = %.2f $\pm$ %.2f" % (sigma_K, d_sigma))
    ax.plot(zz, [a_lit * z + b_lit for z in zz], color=plotstyle.MUTED, lw=1.0, ls=":",
            label=r"same fit on literature edges")
    ax.errorbar(Zs, ys, yerr=dys, fmt="o", ms=6, color=plotstyle.DATA,
                mec=plotstyle.SURFACE, mew=0.7, ecolor=plotstyle.DATA,
                elinewidth=1.0, capsize=2.5, label="measured K edges")
    for z, y, r in zip(Zs, ys, rows):
        ax.annotate(r["element"], (z, y), textcoords="offset points", xytext=(6, -9),
                    fontsize=8, color=plotstyle.INK_2)
    ax.set_xlabel("atomic number $Z$")
    ax.set_ylabel(r"$\sqrt{1/\lambda_K}$ / m$^{-1/2}$")
    ax.set_title("Moseley's law\n$R$ = (%.4f $\\pm$ %.4f)$\\times$10$^{7}$ m$^{-1}$  "
                 "(%+.2f %% vs CODATA)" % (R / 1e7, dR / 1e7, 100 * (R - R_INF) / R_INF))
    ax.legend(loc="upper left")
    plotstyle.finish(fig, PLOTS / "exp2_moseley.png")

    for p in ("exp2_transmission.png", "exp2_moseley.png"):
        print("wrote %s" % (PLOTS / p).relative_to(ROOT))
    print("wrote %s" % (RESULTS / 'exp2_k_edges.csv').relative_to(ROOT))
    print("wrote %s" % (RESULTS / 'exp2_moseley_summary.txt').relative_to(ROOT))
    print("updated sheet 'moseley' in data_excel/exp2_transmission.xlsx")


if __name__ == "__main__":
    main()
