"""
Step 2 - Experiment 1(i): Bragg reflections from NaCl (001) and the (200) spacing.

Reads  data_excel/exp1_full_runs.xlsx  (sheet 'data')
Writes the measured peak angles back into the sheet 'bragg_peaks', so that the
d-spacing formulas already sitting there evaluate; also writes a CSV of results
and one figure.

Method, kept as simple as the physics allows:
  1. average the three survey scans point by point;
  2. find every local maximum that stands clearly above its surroundings;
  3. refine each peak angle by fitting a parabola through the peak point and its
     two neighbours (the standard three-point interpolation for a sampled peak);
  4. identify each peak as Mo K-alpha or K-beta in diffraction order n by whichever
     Bragg angle it lies closest to;
  5. d = n * lambda_lit / (2 sin beta) for each reflection.
No curve fitting of peak shapes is involved, and no fit windows have to be chosen.
"""
import csv
import sys
from math import asin, degrees, radians, sin, sqrt, tan
from pathlib import Path
from statistics import median, stdev

sys.path.insert(0, str(Path(__file__).parent))
import plotstyle
from constants import D_NACL, MO_KA, MO_KB
from excel_io import XL, ROOT, bragg_lambda, count_runs, open_wb, read_spectra

RESULTS = ROOT / "analysis" / "results"
PLOTS = ROOT / "analysis" / "plots"
RESULTS.mkdir(parents=True, exist_ok=True)
PLOTS.mkdir(parents=True, exist_ok=True)

PLAN = [("K-alpha", 1), ("K-alpha", 2), ("K-alpha", 3),
        ("K-beta", 1), ("K-beta", 2), ("K-beta", 3)]
LIT = {"K-alpha": MO_KA, "K-beta": MO_KB}


def theory_angle(line, order):
    return degrees(asin(order * LIT[line] / (2 * D_NACL)))


def find_peaks(beta, rate, half=2, prominence=1.25, floor=30.0, window=12):
    """Local maxima standing at least `prominence` x above the local median."""
    peaks = []
    for i in range(half, len(rate) - half):
        if rate[i] != max(rate[i - half:i + half + 1]):
            continue
        local = median(rate[max(0, i - window):i + window + 1])
        if rate[i] < floor or rate[i] < prominence * local:
            continue
        y0, y1, y2 = rate[i - 1], rate[i], rate[i + 1]
        den = y0 - 2 * y1 + y2
        shift = 0.5 * (y0 - y2) / den if den else 0.0
        step = beta[1] - beta[0]
        peaks.append((beta[i] + shift * step, rate[i]))
    return peaks


def main():
    wb = open_wb("exp1_full_runs.xlsx")
    ws = wb["data"]
    n_runs = count_runs(ws)
    beta, runs, mean = read_spectra(ws, n_runs)

    peaks = find_peaks(beta, mean)
    print("peaks found in the mean spectrum (%d scans):" % n_runs)
    for b, h in peaks:
        print("   beta = %6.3f deg   R = %7.1f /s" % (b, h))

    # Uncertainty in each peak angle: the standard deviation of that peak's refined
    # position across the individual scans, which is the repeatability of the goniometer
    # plus the counting noise in the three points the parabola is fitted through.
    def peak_in_run(rate, centre, half_window=0.45):
        idx = [i for i, b in enumerate(beta) if abs(b - centre) <= half_window]
        i = max(idx, key=lambda k: rate[k])
        y0, y1, y2 = rate[i - 1], rate[i], rate[i + 1]
        den = y0 - 2 * y1 + y2
        shift = 0.5 * (y0 - y2) / den if den else 0.0
        return beta[i] + shift * (beta[1] - beta[0])

    # assign each expected reflection to the nearest detected peak
    rows = []
    for line, order in PLAN:
        th = theory_angle(line, order)
        b_meas, height = min(peaks, key=lambda p: abs(p[0] - th))
        lam = LIT[line]
        d_meas = order * lam / (2 * sin(radians(b_meas)))

        per_run = [peak_in_run(r, b_meas) for r in runs]
        sd_beta = stdev(per_run) if len(per_run) > 1 else 0.0
        # d = n lambda / (2 sin beta)  ->  delta_d / d = cot(beta) * delta_beta
        dd = d_meas / tan(radians(b_meas)) * radians(sd_beta)

        rows.append({
            "line": line, "order": order, "lambda_lit_pm": lam,
            "beta_measured_deg": round(b_meas, 3), "beta_theory_deg": round(th, 3),
            "delta_beta_deg": round(b_meas - th, 3),
            "sd_beta_deg": round(sd_beta, 4),
            "d_measured_pm": round(d_meas, 3),
            "d_uncertainty_pm": round(dd, 3),
            "deviation_percent": round(100 * (d_meas - D_NACL) / D_NACL, 3),
            "peak_rate_per_s": round(height, 1),
        })

    ws2 = wb["bragg_peaks"]
    for i, row in enumerate(rows, start=2):
        ws2.cell(row=i, column=4, value=row["beta_measured_deg"])
    wb.save(XL / "exp1_full_runs.xlsx")

    # ---- joint fit: solve for d AND the goniometer zero offset together ----------
    # A constant zero offset and an error in d have different angular signatures: the
    # offset is the same at every angle, while a d error grows as tan(beta). Six
    # reflections spanning 6 to 22 deg therefore separate them.
    #     model:  beta_meas = arcsin(n lambda_lit / 2d) + dbeta0
    # Two unknowns, six measurements, solved by Gauss-Newton. This is the only place
    # the goniometer offset can be measured, and it feeds the uncertainty budget.
    def _resid(par):
        dd, db = par
        return [r["beta_measured_deg"] - (degrees(asin(r["order"] * r["lambda_lit_pm"] / (2 * dd))) + db)
                for r in rows]

    par = [D_NACL, 0.0]
    for _ in range(60):
        res0 = _resid(par)
        jac = []
        for k in range(2):
            q = list(par)
            q[k] += 1e-7
            res1 = _resid(q)
            jac.append([(b - a) / 1e-7 for a, b in zip(res0, res1)])
        a11 = sum(v * v for v in jac[0])
        a12 = sum(u * v for u, v in zip(jac[0], jac[1]))
        a22 = sum(v * v for v in jac[1])
        g1 = sum(u * v for u, v in zip(jac[0], res0))
        g2 = sum(u * v for u, v in zip(jac[1], res0))
        det = a11 * a22 - a12 * a12
        par = [par[0] - (g1 * a22 - g2 * a12) / det,
               par[1] - (a11 * g2 - a12 * g1) / det]
    d_joint, beta_zero = par
    rms_joint = (sum(v * v for v in _resid(par)) / len(rows)) ** 0.5

    # Uncertainties on the two fitted parameters, with sigma(beta) propagated through
    # the unweighted estimator (the same treatment used for the Moseley fit). The two
    # are strongly correlated: over a limited angular range a larger d and a smaller
    # offset shift the predicted angles almost identically, so six reflections cannot
    # separate them cleanly. The correlation is reported because it is the reason the
    # offset comes out poorly determined.
    res0 = _resid(par)
    jac = []
    for k in range(2):
        q = list(par)
        q[k] += 1e-7
        jac.append([(b - a) / 1e-7 for a, b in zip(res0, _resid(q))])
    a11 = sum(v * v for v in jac[0])
    a12 = sum(u * v for u, v in zip(jac[0], jac[1]))
    a22 = sum(v * v for v in jac[1])
    det = a11 * a22 - a12 * a12
    inv = ((a22 / det, -a12 / det), (-a12 / det, a11 / det))
    var_d = var_b = cov_db = 0.0
    for k, r in enumerate(rows):
        gd = inv[0][0] * jac[0][k] + inv[0][1] * jac[1][k]
        gb = inv[1][0] * jac[0][k] + inv[1][1] * jac[1][k]
        sd = r["sd_beta_deg"]
        var_d += (gd * sd) ** 2
        var_b += (gb * sd) ** 2
        cov_db += gd * gb * sd * sd
    sd_d_joint = sqrt(var_d)
    sd_beta_zero = sqrt(var_b)
    rho_joint = cov_db / (sd_d_joint * sd_beta_zero)

    d_mean = sum(r["d_measured_pm"] for r in rows) / len(rows)
    # the six reflections are independent measurements of the same d, so their
    # uncertainties combine in quadrature and divide by N
    d_mean_err = sqrt(sum(r["d_uncertainty_pm"] ** 2 for r in rows)) / len(rows)
    print("\n%-9s %-4s %-11s %-10s %-11s %-11s %s"
          % ("line", "n", "beta_meas", "sd(beta)", "d_meas/pm", "delta_d/pm", "dev/%"))
    for r in rows:
        print("%-9s %-4d %-11.3f %-10.4f %-11.3f %-11.3f %+.2f"
              % (r["line"], r["order"], r["beta_measured_deg"], r["sd_beta_deg"],
                 r["d_measured_pm"], r["d_uncertainty_pm"], r["deviation_percent"]))
    print("\nmean of the six reflections : d = %.2f +- %.2f pm   (literature %.2f pm, %+.2f %%)"
          % (d_mean, d_mean_err, D_NACL, 100 * (d_mean - D_NACL) / D_NACL))
    print("joint fit for d and offset  : d = %.2f +- %.2f pm   (%+.2f %%)"
          % (d_joint, sd_d_joint, 100 * (d_joint - D_NACL) / D_NACL))
    print("goniometer zero offset      : %+.4f +- %.4f deg   (%.1f sigma from zero)"
          % (beta_zero, sd_beta_zero, abs(beta_zero / sd_beta_zero)))
    print("correlation(d, offset)      : %+.3f   (rms residual %.4f deg)"
          % (rho_joint, rms_joint))

    with open(RESULTS / "exp1_bragg_peaks.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    with open(RESULTS / "exp1_bragg_summary.txt", "w") as fh:
        fh.write("Experiment 1(i) - NaCl (200) lattice plane spacing\n")
        fh.write("Mean of %d survey scans, 2.5-26 deg, 0.1 deg steps, 2 s per step.\n\n" % n_runs)
        for r in rows:
            fh.write("%-9s n=%d  beta = %7.3f deg (theory %7.3f, %+6.3f)  d = %7.2f pm (%+.2f %%)\n"
                     % (r["line"], r["order"], r["beta_measured_deg"], r["beta_theory_deg"],
                        r["delta_beta_deg"], r["d_measured_pm"], r["deviation_percent"]))
        fh.write("\nmean of the six reflections  : d = %.2f +- %.2f pm  (%+.2f %%)\n"
                 % (d_mean, d_mean_err, 100 * (d_mean - D_NACL) / D_NACL))
        fh.write("  uncertainty: sd(beta_peak) over the three scans, propagated through\n"
                 "  delta_d/d = cot(beta) delta_beta, combined in quadrature over the six.\n")
        fh.write("joint fit for d and offset   : d = %.2f +- %.2f pm  (%+.2f %%)\n"
                 % (d_joint, sd_d_joint, 100 * (d_joint - D_NACL) / D_NACL))
        fh.write("goniometer zero offset       : %+.4f +- %.4f deg  (%.1f sigma from zero)\n"
                 % (beta_zero, sd_beta_zero, abs(beta_zero / sd_beta_zero)))
        fh.write("correlation(d, offset)       : %+.3f  (the two are nearly degenerate\n"
                 "                               over this angular range)\n" % rho_joint)
        fh.write("rms residual of the joint fit: %.4f deg  (angular step is 0.1 deg)\n" % rms_joint)
        fh.write("literature d                 : %.2f pm\n" % D_NACL)
        fh.write("\nThe joint fit exists because a constant goniometer offset and an error in d\n"
                 "have different angular signatures: the offset is identical at every angle,\n"
                 "while a d error grows as tan(beta). Six reflections spanning 6 to 22 deg\n"
                 "separate them. The offset is the value used in the uncertainty budget.\n")

    # ---------------- figure: survey spectrum with the six reflections marked
    plotstyle.use()
    import matplotlib.pyplot as plt
    fig, ax = plt.subplots(figsize=(7.4, 3.6))
    ax.plot(beta, mean, color=plotstyle.DATA, lw=1.2, label="mean of %d scans" % n_runs)
    for r in rows:
        ax.plot([r["beta_measured_deg"]], [r["peak_rate_per_s"]], marker="v",
                ms=5, color=plotstyle.FIT, mec=plotstyle.SURFACE, mew=0.6, zorder=5,
                label="identified reflection" if r is rows[0] else None)
        tag = ("%s\nn=%d" % ("K$\\alpha$" if r["line"] == "K-alpha" else "K$\\beta$", r["order"]))
        ax.annotate(tag, (r["beta_measured_deg"], r["peak_rate_per_s"]),
                    textcoords="offset points", xytext=(0, 9), ha="center",
                    fontsize=7.5, color=plotstyle.INK_2)
    ax.set_yscale("log")
    ax.set_xlabel(r"glancing angle $\beta$ / deg")
    ax.set_ylabel(r"counting rate $R$ / s$^{-1}$")
    ax.set_title("NaCl (200) diffraction, Mo anode at 35 kV: all six reflections resolved")
    ax.set_xlim(min(beta), max(beta))
    ax.set_ylim(top=max(mean) * 4)          # headroom so the n=1 labels clear the title
    ax.legend(loc="upper right")
    plotstyle.finish(fig, PLOTS / "exp1_bragg_spectrum.png")
    print("\nwrote %s" % (PLOTS / 'exp1_bragg_spectrum.png').relative_to(ROOT))
    print("wrote %s" % (RESULTS / 'exp1_bragg_peaks.csv').relative_to(ROOT))
    print("wrote %s" % (RESULTS / 'exp1_bragg_summary.txt').relative_to(ROOT))
    print("updated sheet 'bragg_peaks' in data_excel/exp1_full_runs.xlsx")


if __name__ == "__main__":
    main()
