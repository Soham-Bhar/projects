"""
Generates every figure and every quoted number for the Paschen-curve report.

Reads the raw readings straight from data_plasma.xlsx (Sheet1), so the report,
the analysis workbook and these figures all trace to the same source.

Run:  python make_figures.py
Writes figures/*.png and report_numbers.json
"""

import json, os
import numpy as np
import openpyxl
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from scipy.optimize import curve_fit

XLSX = "../data_plasma.xlsx"
OUT = "figures"
os.makedirs(OUT, exist_ok=True)

A_LIT, B_LIT, EP_MAX, E = 20.0, 487.0, 1140.0, np.e
U_SUPPLY = 764.0

# handbook Paschen minimum for air
U_REF, PD_REF = 327.0, 0.760          # V, Pa.m
DP, DD, DU = 0.5, 0.005, 5.0          # hPa, mm, V (see errors.py)

plt.rcParams.update({
    "font.family": "serif",
    "font.serif": ["CMU Serif", "DejaVu Serif"],
    "mathtext.fontset": "cm",
    "font.size": 11, "axes.labelsize": 12, "axes.titlesize": 12,
    "legend.fontsize": 10, "xtick.labelsize": 10, "ytick.labelsize": 10,
    "axes.grid": True, "grid.alpha": 0.25, "grid.linewidth": 0.6,
    "axes.linewidth": 0.9, "figure.dpi": 200, "savefig.dpi": 200,
    "savefig.bbox": "tight", "legend.frameon": True, "legend.framealpha": 0.92,
})

COL = {4.0: "#C00000", 5.0: "#ED7D31", 6.0: "#2E75B6", 8.0: "#548235"}
MK = {4.0: "o", 5.0: "s", 6.0: "^", 8.0: "D"}
PS = [4.0, 5.0, 6.0, 8.0]

RUNS = {4.0: (["S", "T", "U"], range(24, 34),
              [2.9, 3.0, 3.1, 3.4, 3.7, 4.0, 4.4, 4.8, 5.2, 5.6]),
        5.0: (["N", "O", "P"], range(9, 34), None),
        6.0: (["C", "D", "E", "F"], range(5, 34), None),
        8.0: (["I", "J", "K"], range(5, 34), None)}


def load():
    ws = openpyxl.load_workbook(XLSX)["Sheet1"]
    out = {}
    for p, (cols, rows, gaps) in RUNS.items():
        d, u, nrep = [], [], []
        for i, r in enumerate(rows):
            v = [ws["%s%d" % (c, r)].value for c in cols]
            v = [x for x in v if isinstance(x, (int, float))]
            if not v:
                continue
            d.append(gaps[i] if gaps else ws["A%d" % r].value)
            u.append(sum(v) / len(v)); nrep.append(len(v))
        out[p] = (np.array(d, float), np.array(u, float), np.array(nrep))
    return out


DATA = load()


def linfit(x, y):
    n = len(x)
    Sx, Sy, Sxx, Sxy, Syy = x.sum(), y.sum(), (x * x).sum(), (x * y).sum(), (y * y).sum()
    m = (n * Sxy - Sx * Sy) / (n * Sxx - Sx ** 2)
    c = (Sy - m * Sx) / n
    r2 = (n * Sxy - Sx * Sy) ** 2 / ((n * Sxx - Sx ** 2) * (n * Syy - Sy ** 2))
    return m, c, r2


def paschen(pd, umin, pdmin):
    x = np.maximum(np.asarray(pd, float) / pdmin, 1 / E + 1e-6)
    return umin * x / (1 + np.log(x))


def nlfit(pd, u):
    best = None
    for p0 in [(430, 0.8), (450, 1.5), (500, 2.2), (550, 3.0), (600, 1.0)]:
        try:
            po, _ = curve_fit(paschen, pd, u, p0=p0,
                              bounds=([150, 0.05], [1500, 12]), maxfev=300000)
        except Exception:
            continue
        s = ((u - paschen(pd, *po)) ** 2).sum()
        if best is None or s < best[0]:
            best = (s, po)
    s, po = best
    return po[0], po[1], np.sqrt(s / len(u))


N = {"A_lit": A_LIT, "B_lit": B_LIT, "Ep_max": EP_MAX, "U_supply": U_SUPPLY,
     "U_ref": U_REF, "pd_ref": PD_REF, "runs": {}}

for p in PS:
    d, u, nrep = DATA[p]
    pd = 0.1 * p * d
    keep = u / pd <= EP_MAX
    i = int(np.argmin(u))
    x, y = np.log(d[keep]), (d / u)[keep]
    m, c, r2 = linfit(x, y)
    B_lin = 10 / (m * p)
    K_lin = 0.1 * A_LIT * p * np.exp(-c / m)
    um, pm, rms = nlfit(pd[keep], u[keep])
    K7 = u[i] * A_LIT / (E * B_LIT)
    K9 = A_LIT * (0.1 * p * d[i]) / E
    N["runs"][str(p)] = {
        "p": p, "n": len(d), "n_rep_min": int(nrep.min()), "n_rep_max": int(nrep.max()),
        "d_lo": float(d.min()), "d_hi": float(d.max()),
        "U_lo": float(u.min()), "U_hi": float(u.max()),
        "U_min": float(u[i]), "d_min": float(d[i]),
        "pd_min_hPamm": float(p * d[i]), "pd_min_SI": float(0.1 * p * d[i]),
        "B_from_min": float(u[i] / (0.1 * p * d[i])),
        "Ep_max_obs": float((u / pd).max()), "n_fit": int(keep.sum()),
        "d_fit_lo": float(d[keep][0]),
        "lin_m": m, "lin_c": c, "lin_r2": r2, "lin_B": B_lin,
        "lin_K": K_lin, "lin_gamma": 1 / (np.exp(K_lin) - 1),
        "K7": K7, "gamma7": 1 / (np.exp(K7) - 1),
        "K9": K9, "gamma9": 1 / (np.exp(K9) - 1),
        "nl_Umin": um, "nl_pdmin": pm, "nl_rms": rms,
        "nl_B": um / pm, "nl_K": A_LIT * pm / E,
        "nl_gamma": 1 / (np.exp(A_LIT * pm / E) - 1),
    }

use = [5.0, 6.0, 8.0]
g7 = [N["runs"][str(p)]["gamma7"] for p in use]
Um = [N["runs"][str(p)]["U_min"] for p in use]
N["adopted"] = {
    "gamma": float(np.mean(g7)),
    "spread_frac": float((max(g7) - min(g7)) / np.mean(g7)),
    "U_min_mean": float(np.mean(Um)),
    "U_min_spread_frac": float((max(Um) - min(Um)) / np.mean(Um)),
    "K_mean": float(np.mean(Um) * A_LIT / (E * B_LIT)),
}
# reference gamma, two routes from the same handbook minimum
K7r = U_REF * A_LIT / (E * B_LIT)
K9r = A_LIT * PD_REF / E
N["reference"] = {
    "K7": K7r, "gamma7": 1 / (np.exp(K7r) - 1),
    "K9": K9r, "gamma9": 1 / (np.exp(K9r) - 1),
    "B_implied": U_REF / PD_REF,
    "ratio7": (1 / (np.exp(K7r) - 1)) / N["adopted"]["gamma"],
    "ratio9": (1 / (np.exp(K9r) - 1)) / N["adopted"]["gamma"],
    "disc7_pct": abs(N["adopted"]["gamma"] - 1 / (np.exp(K7r) - 1)) / (1 / (np.exp(K7r) - 1)) * 100,
    "disc9_pct": abs(N["adopted"]["gamma"] - 1 / (np.exp(K9r) - 1)) / (1 / (np.exp(K9r) - 1)) * 100,
    "U_min_disc_pct": (N["adopted"]["U_min_mean"] - U_REF) / U_REF * 100,
    "pd_min_ratio_lo": min(N["runs"][str(p)]["pd_min_SI"] for p in use) / PD_REF,
    "pd_min_ratio_hi": max(N["runs"][str(p)]["pd_min_SI"] for p in use) / PD_REF,
}

# ---------------------------------------------------------------- Figure 1
fig, ax = plt.subplots(figsize=(7.0, 4.3))
xs = np.logspace(np.log10(0.38), np.log10(40), 600)
ax.plot(xs, xs / (1 + np.log(xs)), color="#1f3864", lw=2.0)
ax.axvline(1 / E, color="#C00000", ls=":", lw=1.4)
ax.plot([1], [1], "o", color="#C00000", ms=7, zorder=5)
ax.set_xscale("log"); ax.set_xlim(0.3, 40); ax.set_ylim(0, 8)
ax.set_xlabel(r"$pd\,/\,(pd)_{\mathrm{min}}$")
ax.set_ylabel(r"$U_{\mathrm{br}}\,/\,U_{\mathrm{min}}$")
ax.annotate("left branch\ntoo few ionising collisions", xy=(0.43, 3.1),
            xytext=(0.45, 6.3), fontsize=9.5, ha="left",
            arrowprops=dict(arrowstyle="->", lw=1.0, color="#444"))
ax.annotate("right branch\nenergy lost between collisions",
            xy=(15, 4.04), xytext=(1.9, 0.5), fontsize=9.5, ha="left",
            arrowprops=dict(arrowstyle="->", lw=1.0, color="#444"))
ax.annotate(r"minimum at $pd=(pd)_{\mathrm{min}}$", xy=(1, 1),
            xytext=(1.25, 2.1), fontsize=9.5,
            arrowprops=dict(arrowstyle="->", lw=1.0, color="#C00000"))
ax.text(1 / E * 0.93, 4.0, r"pole at $pd=(pd)_{\mathrm{min}}/e$",
        rotation=90, va="center", ha="right", fontsize=9, color="#C00000")
fig.savefig(f"{OUT}/fig_theory.png"); plt.close(fig)

# ---------------------------------------------------------------- Figure 3
fig, axes = plt.subplots(1, 2, figsize=(11.2, 4.4))
for ax, mode in zip(axes, ("d", "pd")):
    for p in PS:
        d, u, _ = DATA[p]
        xv = d if mode == "d" else p * d
        ax.plot(xv, u, MK[p] + "-", color=COL[p], ms=4.4, lw=1.1,
                mfc=COL[p], mec=COL[p], label="%.0f hPa" % p)
        i = int(np.argmin(u))
        xe = p * d[i] * np.hypot(DP / p, DD / d[i]) if mode == "pd" else DD
        ax.plot(xv[i], u[i], "*", color=COL[p], ms=12, mec="k", mew=0.5, zorder=5)
        ax.errorbar(xv[i], u[i], xerr=xe, yerr=[[DU], [0.0]], fmt="none",
                    ecolor="k", elinewidth=1.3, capsize=3.5, capthick=1.3, zorder=7)
    ax.axhline(U_SUPPLY, color="#777", ls="--", lw=1.0)
    ax.legend(loc="upper right", ncol=2)
axes[0].text(0.15, U_SUPPLY + 12, "supply ceiling 764 V", fontsize=8.5,
             color="#555", ha="left")
axes[0].set_xlabel(r"$d$ / mm"); axes[0].set_ylabel(r"$U_{\mathrm{br}}$ / V")
axes[1].set_xlabel(r"$pd$ / hPa$\cdot$mm"); axes[1].set_ylabel(r"$U_{\mathrm{br}}$ / V")
axes[1].set_xscale("log")
axes[0].set_title("(a) against gap")
fig.suptitle(""); axes[1].set_title("(b) against $pd$")
for ax in axes:
    ax.set_ylim(390, 820)
fig.tight_layout()
fig.savefig(f"{OUT}/fig_paschen.png"); plt.close(fig)

# ---------------------------------------------------------------- Figure 4
fig, ax = plt.subplots(figsize=(7.2, 4.5))
for p in PS:
    d, u, _ = DATA[p]
    pd = 0.1 * p * d
    keep = u / pd <= EP_MAX
    r = N["runs"][str(p)]
    lab = "%.0f hPa" % p if p == 4.0 else "%.0f hPa,  $R^2$ = %.3f" % (p, r["lin_r2"])
    ax.plot(np.log(d[keep]), (d / u)[keep], MK[p], color=COL[p], ms=5, label=lab)
    ax.plot(np.log(d[~keep]), (d / u)[~keep], MK[p], color=COL[p], ms=5,
            mfc="none", alpha=0.55)
    if p != 4.0:                      # 4 hPa is shown as data only, not fitted
        xx = np.linspace(np.log(d[keep]).min(), np.log(d[keep]).max(), 50)
        ax.plot(xx, r["lin_m"] * xx + r["lin_c"], "-", color=COL[p], lw=1.4)
ax.set_xlabel(r"$\ln(d\,/\,\mathrm{mm})$")
ax.set_ylabel(r"$d\,/\,U_{\mathrm{br}}$   (mm V$^{-1}$)")
ax.legend(loc="upper left")
ax.text(0.98, 0.04, "open symbols: $E/p > 1140$ V (Pa m)$^{-1}$, excluded",
        transform=ax.transAxes, ha="right", fontsize=9, color="#555")
fig.savefig(f"{OUT}/fig_linear.png"); plt.close(fig)

# ---------------------------------------------------------------- Figure 5
fig, ax = plt.subplots(figsize=(7.2, 4.5))
for p in PS:
    d, u, _ = DATA[p]
    pd = 0.1 * p * d
    keep = u / pd <= EP_MAX
    r = N["runs"][str(p)]
    ax.plot(pd[keep], u[keep], MK[p], color=COL[p], ms=5, label="%.0f hPa" % p)
    ax.plot(pd[~keep], u[~keep], MK[p], color=COL[p], ms=5, mfc="none", alpha=0.5)
    if p != 4.0:                      # 4 hPa is shown as data only, not fitted
        xx = np.linspace(pd[keep].min(), pd[keep].max(), 200)
        ax.plot(xx, paschen(xx, r["nl_Umin"], r["nl_pdmin"]), "-", color=COL[p], lw=1.4)
xx = np.linspace(0.3, 4.6, 300)
ax.plot(xx, paschen(xx, U_REF, PD_REF), "k--", lw=1.6,
        label="handbook air minimum")
ax.set_xlabel(r"$pd$ / Pa$\cdot$m"); ax.set_ylabel(r"$U_{\mathrm{br}}$ / V")
ax.set_ylim(280, 820); ax.set_xlim(0, 4.7)
ax.legend(loc="upper right", ncol=2)
fig.savefig(f"{OUT}/fig_nlsq.png"); plt.close(fig)

json.dump(N, open("report_numbers.json", "w"), indent=2)

print("figures written to %s/" % OUT)
print("\n%-6s %4s %8s %7s %9s %8s %9s %10s" %
      ("p/hPa", "n", "U_min/V", "d_min", "(pd)min", "R^2", "B_lin", "gamma(7)"))
for p in PS:
    r = N["runs"][str(p)]
    print("%-6.0f %4d %8.1f %7.2f %9.2f %8.4f %9.1f %10.3e" %
          (p, r["n"], r["U_min"], r["d_min"], r["pd_min_hPamm"],
           r["lin_r2"], r["lin_B"], r["gamma7"]))
a, q = N["adopted"], N["reference"]
print("\nadopted gamma = %.3e  (spread %.1f%%)" % (a["gamma"], 100 * a["spread_frac"]))
print("U_min mean    = %.1f V (spread %.1f%%), vs handbook %.0f V -> %+.1f%%"
      % (a["U_min_mean"], 100 * a["U_min_spread_frac"], U_REF, q["U_min_disc_pct"]))
print("reference gamma: Eq7 %.2e (x%.2f, %.0f%%)   Eq9 %.2e (x%.2f, %.0f%%)"
      % (q["gamma7"], q["ratio7"], q["disc7_pct"],
         q["gamma9"], q["ratio9"], q["disc9_pct"]))
print("handbook pair implies B = %.0f (Pa.m)^-1 vs Table 1 value 487" % q["B_implied"])
print("measured (pd)min / handbook = %.1f to %.1f" % (q["pd_min_ratio_lo"], q["pd_min_ratio_hi"]))

# ---------------------------------------------------------------- scaling tests
lp = np.log([4.0 if False else p for p in use])
ld = np.log([N["runs"][str(p)]["d_min"] for p in use])
lpd = np.log([N["runs"][str(p)]["pd_min_hPamm"] for p in use])
nd = np.polyfit(lp, ld, 1)[0]
npd = np.polyfit(lp, lpd, 1)[0]

# (a) can a constant pressure offset make (pd)min constant?
from scipy.optimize import minimize_scalar
dmin = np.array([N["runs"][str(p)]["d_min"] for p in use])
pv = np.array(use)
def spread_p(dp):
    v = (pv + dp) * dmin
    return (v.max() - v.min()) / v.mean()
rp = minimize_scalar(spread_p, bounds=(-3.9, 20), method="bounded")
# (b) can a constant gap offset do it?
def spread_d(dd):
    v = pv * (dmin + dd)
    return (v.max() - v.min()) / v.mean()
rd = minimize_scalar(spread_d, bounds=(-1.2, 20), method="bounded")
pd_off = float(np.mean(pv * (dmin + rd.x)))

N["scaling"] = {
    "exp_d_min": float(nd), "exp_pd_min": float(npd),
    "p_offset_best": float(rp.x), "p_offset_resid_spread": float(rp.fun),
    "d_offset_best": float(rd.x), "d_offset_resid_spread": float(rd.fun),
    "pd_min_after_d_offset_hPamm": pd_off,
    "pd_min_after_d_offset_ratio": pd_off / (10 * PD_REF),
    "pd_ref_hPamm": 10 * PD_REF,
}
json.dump(N, open("report_numbers.json", "w"), indent=2)
s = N["scaling"]
print("\n--- scaling of the minimum across 5, 6, 8 hPa ---")
print("  d_min  propto p^%.2f   (theory: -1)" % s["exp_d_min"])
print("  (pd)min propto p^%.2f  (theory:  0)" % s["exp_pd_min"])
print("  best constant PRESSURE offset %+.2f hPa -> residual spread %.1f%%"
      % (s["p_offset_best"], 100 * s["p_offset_resid_spread"]))
print("  best constant GAP offset      %+.2f mm  -> residual spread %.1f%%"
      % (s["d_offset_best"], 100 * s["d_offset_resid_spread"]))
print("  but then (pd)min = %.1f hPa.mm = %.1f x handbook %.1f hPa.mm"
      % (s["pd_min_after_d_offset_hPamm"], s["pd_min_after_d_offset_ratio"], s["pd_ref_hPamm"]))
print("  max observed E/p = %.0f V/(Pa.m) at 6 hPa (stated limit 1140)"
      % N["runs"]["6.0"]["Ep_max_obs"])

# ------------------------------------------- robustness of gamma to A and B
# Manual Table 1 (air):             A = 20,    B = 487   (Pa.m)^-1
# Alternative tabulation for air:   A = 112.50 (kPa.cm)^-1, B = 2737.50 V/(kPa.cm)
#   1 kPa.cm = 10 Pa.m, so these become A = 11.25 (Pa.m)^-1, B = 273.75 V/(Pa.m)
A2, B2 = 112.50 / 10, 2737.50 / 10
Um_mean = N["adopted"]["U_min_mean"]
K_alt = Um_mean * A2 / (E * B2)
# both gammas must come from the SAME U_min, or the comparison mixes the
# mean-of-gammas with gamma-of-the-mean and overstates the shift
K_man = Um_mean * A_LIT / (E * B_LIT)
g_man = 1.0 / (np.exp(K_man) - 1.0)
B_lin_mean = float(np.mean([N["runs"][str(p)]["lin_B"] for p in use]))
N["constants_check"] = {
    "A_alt": A2, "B_alt": B2,
    "ratio_manual": A_LIT / B_LIT, "ratio_alt": A2 / B2,
    "ratio_diff_pct": abs(A_LIT / B_LIT - A2 / B2) / (A_LIT / B_LIT) * 100,
    "K_alt": K_alt, "gamma_alt": 1 / (np.exp(K_alt) - 1),
    "gamma_manual_same_Umin": g_man,
    "gamma_shift_pct": abs(1 / (np.exp(K_alt) - 1) - g_man) / g_man * 100,
    "B_lin_mean": B_lin_mean,
    "B_lin_vs_manual_pct": (B_lin_mean - B_LIT) / B_LIT * 100,
    "B_lin_vs_alt_pct": (B_lin_mean - B2) / B2 * 100,
    "Ep_valid_alt_hi": 7500 / 10,
}
json.dump(N, open("report_numbers.json", "w"), indent=2)
c = N["constants_check"]
print("\n--- sensitivity of gamma to the choice of air constants ---")
print("  manual Table 1 : A = %.2f, B = %.2f  ->  A/B = %.6f" % (A_LIT, B_LIT, c["ratio_manual"]))
print("  alternative    : A = %.2f, B = %.2f  ->  A/B = %.6f" % (A2, B2, c["ratio_alt"]))
print("  the two ratios differ by %.3f%%, so gamma shifts by only %.2f%%"
      % (c["ratio_diff_pct"], c["gamma_shift_pct"]))
print("  gamma(manual) = %.3e   gamma(alt) = %.3e" % (N["adopted"]["gamma"], c["gamma_alt"]))
print("  mean fitted B over 5,6,8 hPa = %.1f  -> %+.1f%% vs manual 487, %+.1f%% vs alt %.1f"
      % (B_lin_mean, c["B_lin_vs_manual_pct"], c["B_lin_vs_alt_pct"], B2))
