import numpy as np, openpyxl, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from fit_error import fit_budget

OUT = r"D:\zeeman_effect\figures"
os.makedirs(OUT, exist_ok=True)
ws = openpyxl.load_workbook(r"D:\zeeman_effect\data.xlsx").active

plt.rcParams.update({
    "font.size": 11, "axes.labelsize": 12, "axes.titlesize": 12,
    "legend.fontsize": 9.5, "xtick.labelsize": 10.5, "ytick.labelsize": 10.5,
    "axes.grid": True, "grid.alpha": 0.3, "grid.linewidth": 0.5,
    "figure.dpi": 200, "savefig.dpi": 200, "savefig.bbox": "tight",
    "axes.linewidth": 0.8, "lines.markeredgewidth": 0.8,
})
BLUE, RED, GREY = "#1f3f8f", "#8f1f1f", "#5a5a5a"


def pairs(ci, cb, r0, r1):
    a = np.array([(ws[f"{ci}{r}"].value, ws[f"{cb}{r}"].value) for r in range(r0, r1 + 1)
                  if isinstance(ws[f"{cb}{r}"].value, (int, float))], float)
    return a[:, 0], np.abs(a[:, 1])


I1u, B1u = pairs("A", "B", 7, 22)
I1d, B1d = pairs("E", "F", 7, 22)
I2u, B2u = pairs("A", "B", 28, 43)
I2d, B2d = pairs("F", "G", 28, 43)

c0, lam, nLG, dLG = 2.99792458e8, 643.8e-9, 1.4567, 4.04e-3
K = 2 * dLG * np.sqrt(nLG ** 2 - 1)
P = 4 * np.pi * c0 / K
LIT = 1.75882000838e11

CUR = (20, 16, 12, 8)
Bm = np.array([603.0, 504.1, 381.0, 254.6]) * 1e-3
uB = 5e-3
U_READ = 5.0 / np.sqrt(5)   # um, 0.005 mm per reading, averaged over 5 readings

two = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3
       for I, c in zip(CUR, "EFGH")}
ds = np.array([two[I].mean() / 2 for I in CUR])
u_ds = np.sqrt((np.array([two[I].std(ddof=1) for I in CUR]) / np.sqrt(5) / 2) ** 2
               + (U_READ / 2) ** 2)

# fringe intervals; the manual's "lower fringe" rule assigns each to its lower fringe
IV = {"n-1": "D", "n": "B", "n+1": "C"}
sm, us = {}, {}
for fr, col in IV.items():
    v = np.array([ws[f"{col}{r}"].value for r in range(52, 57)], float) * 1e3
    sm[fr] = v.mean()
    us[fr] = np.hypot(v.std(ddof=1) / np.sqrt(5), U_READ)
s, u_s = sm["n"], us["n"]

# ─── Figure A.2 : magnet calibration ────────────────────────────────────────
fig, ax = plt.subplots(1, 2, figsize=(10.4, 4.0))
a = ax[0]
a.plot(I2u, B2u, "o", ms=5, mfc="none", color=BLUE, label="second setup, increasing $I$")
a.plot(I2d, B2d, "s", ms=4.5, color=BLUE, alpha=0.75, label="second setup, decreasing $I$")
a.plot(I1u, B1u, "^", ms=5, mfc="none", color=RED, label="first setup, increasing $I$")
a.plot(I1d, B1d, "v", ms=4.5, color=RED, alpha=0.75, label="first setup, decreasing $I$")
xx = np.linspace(4, 20.6, 50)
for I, Bv, col in ((np.r_[I2u, I2d], np.r_[B2u, B2d], BLUE),
                   (np.r_[I1u, I1d], np.r_[B1u, B1d], RED)):
    m, c = np.polyfit(I, Bv, 1)
    a.plot(xx, m * xx + c, "-", lw=1.0, color=col, alpha=0.55)
    a.annotate(f"{m:.1f} mT/A", xy=(13.0, m * 13.0 + c), xytext=(10, -16),
               textcoords="offset points", ha="left", fontsize=9.5, color=col)
a.errorbar(list(CUR), Bm * 1e3, yerr=uB * 1e3, fmt="*", ms=11, color="black",
           capsize=3, lw=1.0, zorder=5, label="fields used for $d s$, $\\pm 5$ mT")
a.set_xlabel("Magnet current $I$ (A)")
a.set_ylabel("Flux density $|B|$ (mT)")
a.set_xlim(3.6, 21.2); a.set_ylim(100, 650)
a.legend(loc="upper left", framealpha=0.95, handlelength=1.6)
a.set_title("(a) calibration of $B$ against $I$", fontsize=11.5)

b = ax[1]
for I, Bv, col, mk, lab in ((np.r_[I2u, I2d], np.r_[B2u, B2d], BLUE, "o", "second setup"),
                            (np.r_[I1u, I1d], np.r_[B1u, B1d], RED, "^", "first setup")):
    o = np.argsort(I)
    b.plot(I[o], (Bv / I)[o], mk + "-", ms=4.5, lw=0.9, mfc="none", color=col, label=lab)
b.set_xlabel("Magnet current $I$ (A)")
b.set_ylabel("$|B| / I$  (mT/A)")
b.set_xlim(3.6, 21.2)
b.axvspan(15, 20.5, color="grey", alpha=0.12, lw=0)
b.annotate("4.5% droop over the\nrange: onset of core\nsaturation", xy=(19.0, 30.2),
           xytext=(11.0, 28.6), fontsize=9.5, ha="center",
           arrowprops=dict(arrowstyle="->", lw=0.8, color="black"))
b.legend(loc="lower left", framealpha=0.95)
b.set_title("(b) departure from proportionality", fontsize=11.5)
fig.tight_layout()
fig.savefig(os.path.join(OUT, "calibration.png"))
plt.close(fig)

# ─── Figure A.3 : splitting and e/m against field ───────────────────────────
fig, ax = plt.subplots(1, 2, figsize=(10.4, 4.0))

a = ax[0]
a.errorbar(Bm * 1e3, ds, yerr=u_ds, xerr=uB * 1e3, fmt="o", ms=6, color=BLUE, capsize=3,
           lw=1.0, label="measured $d s$, full uncertainty", zorder=4)
xx = np.linspace(0, 660, 50)
k0 = np.sum(Bm * ds) / np.sum(Bm * Bm)
chi2 = np.sum(((ds - k0 * Bm) / u_ds) ** 2)
a.plot(xx, k0 * xx * 1e-3, "-", lw=1.3, color=BLUE,
       label=f"through origin, {k0:.1f} " + r"$\mu$m/T" + f"  ($\\chi^2 = {chi2:.1f}$, 3 d.o.f.)")
w = 1 / u_ds ** 2
Sw, Sx, Sy = w.sum(), (w * Bm).sum(), (w * ds).sum()
Sxx, Sxy = (w * Bm * Bm).sum(), (w * Bm * ds).sum()
D = Sw * Sxx - Sx * Sx
mf, cf = (Sw * Sxy - Sx * Sy) / D, (Sxx * Sy - Sx * Sxy) / D
ucf = np.sqrt(Sxx / D)
a.plot(xx, mf * xx * 1e-3 + cf, "--", lw=1.2, color=RED,
       label=f"free intercept, ${cf:.1f}\\pm{ucf:.1f}\\,\\mu$m at $B=0$")
a.errorbar(0, cf, yerr=ucf, fmt="D", ms=5, color=RED, capsize=3, lw=1.0)
a.set_xlabel("Flux density $B$ (mT)")
a.set_ylabel(r"Half-splitting $d s$ ($\mu$m)")
a.set_xlim(-25, 660); a.set_ylim(0, 45)
a.legend(loc="upper left", framealpha=0.95, fontsize=8.5)
a.set_title("(a) splitting against field", fontsize=11.5)

b = ax[1]
em = P * (ds / s) / Bm
u_em = em * np.sqrt((u_ds / ds) ** 2 + (u_s / s) ** 2 + (uB / Bm) ** 2)
e4 = P * k0 / s
_, rel4, _ = fit_budget(Bm, ds, u_ds, s, u_s, uB)
u4 = e4 * rel4
b.axhspan((e4 - u4) / 1e11, (e4 + u4) / 1e11, color=BLUE, alpha=0.12, lw=0,
          label=f"four-field fit, ${e4/1e11:.2f}\\pm{u4/1e11:.2f}$")
b.axhline(e4 / 1e11, color=BLUE, ls=":", lw=1.2)
b.axhline(LIT / 1e11, color="black", lw=1.1)
b.annotate("CODATA 1.75882", xy=(243, LIT / 1e11), xytext=(0, -15),
           textcoords="offset points", fontsize=9.5, ha="left")
for fr, ls in (("n-1", (0, (5, 3))), ("n+1", (0, (1, 2)))):
    b.plot(Bm * 1e3, P * (ds / sm[fr]) / Bm / 1e11, ls=ls, lw=1.0, color=GREY,
           marker="", label=f"if the triplet was on fringe ${fr}$")
b.errorbar(Bm * 1e3, em / 1e11, yerr=u_em / 1e11, fmt="o-", ms=6, lw=1.1,
           color=BLUE, capsize=3, label="fringe $n$ (adopted)", zorder=5)
b.set_xlabel("Flux density $B$ (mT)")
b.set_ylabel(r"$e/m$  ($10^{11}$ C kg$^{-1}$)")
b.set_xlim(200, 680); b.set_ylim(1.3, 2.75)
b.legend(loc="upper right", framealpha=0.95, fontsize=8.5)
b.set_title("(b) $e/m$ from each field separately", fontsize=11.5)
fig.tight_layout()
fig.savefig(os.path.join(OUT, "splitting.png"))
plt.close(fig)

print("wrote", os.listdir(OUT))
print(f"adopted s {s:.2f} +- {u_s:.2f}; k0 {k0:.2f} um/T; chi2 {chi2:.2f}")
print(f"free fit {mf:.1f} um/T, intercept {cf:.2f} +- {ucf:.2f}")
print(f"e4 {e4/1e11:.4f}; pointwise {np.round(em/1e11,3)} +- {np.round(u_em/1e11,3)}")
