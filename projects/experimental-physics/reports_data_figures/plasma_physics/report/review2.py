"""
Numbers required by the second review round.

  * the pole test: Eq. 6 forbids breakdown below d_min/e at any voltage
  * the gap-offset hypothesis judged by the gamma it implies, not by micrometer travel
  * how weakly the gauge offset is pinned by the handbook (pd)_min
  * the A/B robustness shift, computed consistently
  * the location of each minimum from a local parabola, with its fit error
"""

import json
import numpy as np
import openpyxl

A, BLIT, E = 20.0, 487.0, np.e
USE = [5.0, 6.0, 8.0]
PD_REF = 7.6                      # hPa.mm
RUNS = {5.0: (["N", "O", "P"], range(9, 34)),
        6.0: (["C", "D", "E", "F"], range(5, 34)),
        8.0: (["I", "J", "K"], range(5, 34))}


def load():
    ws = openpyxl.load_workbook("../data_plasma.xlsx")["Sheet1"]
    out = {}
    for p, (cols, rows) in RUNS.items():
        d, u = [], []
        for r in rows:
            v = [ws["%s%d" % (c, r)].value for c in cols]
            v = [x for x in v if isinstance(x, (int, float))]
            if not v:
                continue
            d.append(ws["A%d" % r].value); u.append(sum(v) / len(v))
        out[p] = (np.array(d, float), np.array(u, float))
    return out


D = load()
out = {}

print("=" * 78)
print("1. THE POLE. Eq. 6 diverges at pd = (pd)min/e, i.e. at d = d_min/e for any p.")
print("   A pressure recalibration cannot move it, since d_min and the pole scale alike.")
print("=" * 78)
print("%5s %10s %10s %12s %10s" % ("p", "d_min", "pole d/e", "smallest d", "ratio"))
pole = {}
for p in USE:
    d, u = D[p]
    dmin = d[int(np.argmin(u))]
    dpole = dmin / E
    pole[p] = dict(d_min=dmin, d_pole=dpole, d_obs=d.min(), ratio=dpole / d.min(),
                   n_inside=int((d < dpole).sum()))
    print("%5.0f %10.3f %10.3f %12.2f %9.1fx   (%d points inside)"
          % (p, dmin, dpole, d.min(), dpole / d.min(), (d < dpole).sum()))
out["pole"] = pole
print("\n   Breakdown was observed %.1f to %.1f times further in than Eq. 6 permits at any voltage."
      % (min(v["ratio"] for v in pole.values()), max(v["ratio"] for v in pole.values())))
print("   Model-independent: no value of A, B or gamma, and no pressure offset, removes it.")

print()
print("=" * 78)
print("2. THE GAP OFFSET, judged by the gamma it implies")
print("=" * 78)
pd_off = 41.5                      # hPa.mm, the value the +3.87 mm offset forces
K_off = A * (0.1 * pd_off) / E
g_off = 1.0 / (np.exp(K_off) - 1.0)
out["gap_offset"] = dict(pd_min=pd_off, K=K_off, gamma=g_off)
print("   +3.87 mm forces (pd)min = %.1f hPa.mm = %.3f Pa.m" % (pd_off, 0.1 * pd_off))
print("   K = A(pd)min/e = %.1f  ->  gamma = 1/(e^K - 1) = %.1e" % (K_off, g_off))
print("   That is the objection. Micrometer travel is not, because a gap offset here means")
print("   the discharge path is not the electrode separation.")

print()
print("=" * 78)
print("3. HOW WELL DOES THE HANDBOOK (pd)min PIN THE GAUGE OFFSET?")
print("=" * 78)
dmin = np.array([D[p][1].argmin() for p in USE])
dmin = np.array([D[p][0][D[p][1].argmin()] for p in USE])
pv = np.array(USE)
print("%8s %12s %12s %10s" % ("offset c", "mean (pd)min", "vs handbook", "spread"))
scan = {}
for c in (0.0, 2.5, 3.0, 3.5, 3.74, 4.0, 4.5):
    v = (pv - c) * dmin
    scan["%.2f" % c] = dict(mean=float(v.mean()), ratio=float(v.mean() / PD_REF),
                            spread=float((v.max() - v.min()) / v.mean()))
    print("%8.2f %12.2f %11.2fx %9.1f%%"
          % (c, v.mean(), v.mean() / PD_REF, 100 * (v.max() - v.min()) / v.mean()))
out["offset_scan"] = scan
print("   Any c between 3.0 and 4.0 lands within about 30% of the handbook value, so")
print("   landing near it is weak corroboration, not a sharp confirmation of 3.74.")

print()
print("=" * 78)
print("4. POSITION ROUTE AFTER THE CORRECTION, against the band and against the adopted value")
print("=" * 78)
G = json.load(open("gauge_offset.json"))
gpos = np.array(G["gamma_pos_cor"])
g_adopt = 1.4291e-3
print("   corrected position-route gamma: %s" % np.array2string(gpos, precision=2))
print("   band 0.37 to 0.72e-2: %d of 3 lie above the top, by up to %.1fx"
      % (int((gpos > 7.204e-3).sum()), gpos.max() / 7.204e-3))
print("   against the adopted depth-route %.3e: %.1f to %.1f times higher"
      % (g_adopt, gpos.min() / g_adopt, gpos.max() / g_adopt))
out["pos_after"] = dict(vals=gpos.tolist(), above_top=int((gpos > 7.204e-3).sum()),
                        max_over_band=float(gpos.max() / 7.204e-3),
                        lo_over_adopted=float(gpos.min() / g_adopt),
                        hi_over_adopted=float(gpos.max() / g_adopt))

print()
print("=" * 78)
print("5. A/B ROBUSTNESS, computed consistently (both from the same U_min)")
print("=" * 78)
Um = np.mean([D[p][1].min() for p in USE])
r1, r2 = 20.0 / 487.0, 11.25 / 273.75
g1 = 1.0 / (np.exp(Um * r1 / E) - 1.0)
g2 = 1.0 / (np.exp(Um * r2 / E) - 1.0)
shift = abs(g2 - g1) / g1 * 100
K = Um * r1 / E
print("   U_min mean %.3f V,  A/B = %.6f vs %.6f  (%.3f%% apart)"
      % (Um, r1, r2, 100 * abs(r2 - r1) / r1))
print("   gamma = %.6e vs %.6e  ->  shift %.3f%%" % (g1, g2, shift))
print("   check against the amplification rule: K r_(A/B) = %.2f x %.5f = %.3f%%"
      % (K, abs(r2 - r1) / r1, 100 * K * abs(r2 - r1) / r1))
out["ab_shift_pct"] = float(shift)

print()
print("=" * 78)
print("6. LOCATION OF EACH MINIMUM FROM A LOCAL PARABOLA")
print("=" * 78)
print("%5s %4s %14s %14s %12s" % ("p", "npts", "d_min grid", "d_min parabola", "fit error"))
par = {}
for p in USE:
    d, u = D[p]
    i = int(np.argmin(u))
    lo, hi = max(i - 3, 0), min(i + 4, len(d))
    x, y = d[lo:hi], u[lo:hi]
    co, cov = np.polyfit(x, y, 2, cov=True)
    a2, b2, _ = co
    dv = -b2 / (2 * a2)
    # error on the vertex from the quadratic and linear coefficients
    dv_err = abs(dv) * np.sqrt(cov[1, 1] / b2 ** 2 + cov[0, 0] / a2 ** 2
                               - 2 * cov[0, 1] / (a2 * b2))
    step = float(np.diff(d[lo:hi]).mean())
    par[p] = dict(d_grid=float(d[i]), d_par=float(dv), d_err=float(dv_err),
                  n=int(hi - lo), step=step)
    print("%5.0f %4d %14.3f %14.3f %12.3f   (grid step %.2f mm)"
          % (p, hi - lo, d[i], dv, dv_err, step))
out["parabola"] = par
print("   The quoted +-0.005 mm is the micrometer. The honest figure is the fit error above,")
print("   between %.0f and %.0f times larger."
      % (min(v["d_err"] for v in par.values()) / 0.005,
         max(v["d_err"] for v in par.values()) / 0.005))

json.dump(out, open("review2.json", "w"), indent=2)
print("\nwrote review2.json")
