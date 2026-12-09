"""
Diagnostic only. Does KEEPING the points that the E/p <= 1140 V/(Pa.m) criterion
throws away improve agreement with theory?

The cut affects only the two FITTED routes. The measured minima, and therefore the
depth route, the position route and the gauge-offset test, do not depend on it.

Benchmarks:
    B        487 (Pa.m)^-1 manual Table 1, 274 alternative tabulation,
             430 implied by the handbook air minimum (327 V at 0.760 Pa.m)
    gamma    3.7e-3 to 7.2e-3, the bracket implied by that same minimum
    (pd)min  0.760 Pa.m

Run:  python validity_cut_test.py
"""

import json
import numpy as np
import openpyxl
from scipy.optimize import curve_fit

A, BLIT, E = 20.0, 487.0, np.e
B_REF_HANDBOOK, B_REF_ALT = 430.26, 273.75
G_LO, G_HI = 3.742e-3, 7.204e-3
PD_REF = 0.760
USE = [5.0, 6.0, 8.0]
GAUGE_OFFSET = 3.74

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
    for p0 in [(430, 0.8), (450, 1.5), (500, 2.2), (550, 3.0), (330, 0.6)]:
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


def run(cut, p_off=0.0):
    """Returns per-pressure (n, B_lin, gamma_lin, R2, B_nl, gamma_nl, pdmin_nl, rms)."""
    rows = {}
    for p in USE:
        d, u = DATA[p]
        p_eff = p - p_off
        pd_si = 0.1 * p_eff * d
        keep = (u / pd_si <= cut) if cut else np.ones(len(d), bool)
        x, y = np.log(d[keep]), (d / u)[keep]
        m, c, r2 = linfit(x, y)
        B_lin = 10 / (m * p_eff)
        K_lin = 0.1 * A * p_eff * np.exp(-c / m)
        g_lin = 1 / (np.exp(K_lin) - 1)
        um, pm, rms = nlfit(pd_si[keep], u[keep])
        K_nl = A * pm / E
        rows[p] = dict(n=int(keep.sum()), B_lin=B_lin, g_lin=g_lin, r2=r2,
                       B_nl=um / pm, g_nl=1 / (np.exp(K_nl) - 1), pdmin_nl=pm,
                       um_nl=um, rms=rms)
    return rows


def summarise(tag, rows):
    B = np.array([rows[p]["B_lin"] for p in USE])
    g = np.array([rows[p]["g_lin"] for p in USE])
    r2 = np.array([rows[p]["r2"] for p in USE])
    Bn = np.array([rows[p]["B_nl"] for p in USE])
    gn = np.array([rows[p]["g_nl"] for p in USE])
    pm = np.array([rows[p]["pdmin_nl"] for p in USE])
    rms = np.array([rows[p]["rms"] for p in USE])
    inb = sum(G_LO <= v <= G_HI for v in g)
    inbn = sum(G_LO <= v <= G_HI for v in gn)
    print("%-26s | %6.0f %6.0f %5.2f %5.3f %2d/3 | %6.0f %7.3f %6.1f %2d/3"
          % (tag, B.mean(), 100 * abs(B.mean() - BLIT) / BLIT, g.mean() * 1e3,
             r2.mean(), inb, Bn.mean(), pm.mean(), min(rms.max(), 9999), inbn))
    return dict(B_lin=B.mean(), g_lin=g.mean(), r2=r2.mean(), in_bracket=inb,
                B_nl=Bn.mean(), g_nl=gn.mean(), pdmin_nl=pm.mean(), rms_max=rms.max())


print("Effect of the E/p validity cut on the two FITTED routes, 5/6/8 hPa means.")
print("gamma is quoted in units of 1e-3. 'in' counts how many of the three runs")
print("land inside the 3.7 to 7.2e-3 reference bracket.\n")
hdr = "%-26s | %6s %6s %5s %5s %4s | %6s %7s %6s %4s" % (
    "fit window", "B_lin", "dev%", "g_lin", "R^2", "in", "B_nl", "pdmin", "rms", "in")
print(hdr); print("-" * len(hdr))

res = {}
res["all"] = summarise("all points kept", run(None))
for cut in (3000, 2000, 1140, 700):
    res[str(cut)] = summarise("E/p <= %d%s" % (cut, "  (report)" if cut == 1140 else ""),
                              run(cut))

print()
print("Same, but with the gauge offset of %.2f hPa also applied:" % GAUGE_OFFSET)
print(hdr); print("-" * len(hdr))
res["all_off"] = summarise("all points kept", run(None, GAUGE_OFFSET))
res["1140_off"] = summarise("E/p <= 1140", run(1140, GAUGE_OFFSET))

print()
print("benchmarks: B = 487 manual / %.0f handbook / %.0f alternative;"
      % (B_REF_HANDBOOK, B_REF_ALT))
print("            gamma 3.7 to 7.2 (1e-3);  (pd)min %.3f Pa.m" % PD_REF)

print("\nper-run detail, all points kept, pressures as read")
r = run(None)
print("%5s %4s %9s %11s %7s %9s %9s %9s" % ("p", "n", "B_lin", "gamma_lin", "R^2",
                                            "B_nl", "U_min_nl", "pdmin_nl"))
for p in USE:
    q = r[p]
    print("%5.0f %4d %9.1f %11.3e %7.4f %9.1f %9.1f %9.3f"
          % (p, q["n"], q["B_lin"], q["g_lin"], q["r2"], q["B_nl"], q["um_nl"], q["pdmin_nl"]))

json.dump({k: {kk: float(vv) for kk, vv in v.items()} for k, v in res.items()},
          open("validity_cut_test.json", "w"), indent=2)

# ---- is the better agreement trustworthy, or just a different segment of a curve?
print("\n" + "=" * 78)
print("consistency across the three runs, and fit quality")
print("=" * 78)
print("%-20s %10s %10s %10s %10s" % ("fit window", "B spread", "g spread", "g factor", "R^2"))
for tag, cut in (("all points kept", None), ("E/p <= 1140", 1140)):
    r = run(cut)
    B = np.array([r[p]["B_lin"] for p in USE])
    g = np.array([r[p]["g_lin"] for p in USE])
    r2 = np.mean([r[p]["r2"] for p in USE])
    print("%-20s %9.1f%% %9.0f%% %9.1fx %10.3f"
          % (tag, 100 * (B.max() - B.min()) / B.mean(),
             100 * (g.max() - g.min()) / g.mean(), g.max() / g.min(), r2))

print("\nresidual structure of the linearisation at 6 hPa (sign runs = curvature)")
for tag, cut in (("all points kept", None), ("E/p <= 1140", 1140)):
    d, u = DATA[6.0]
    pd_si = 0.1 * 6.0 * d
    keep = np.ones(len(d), bool) if cut is None else (u / pd_si <= cut)
    x, y = np.log(d[keep]), (d / u)[keep]
    m, c, _ = linfit(x, y)
    res_ = y - (m * x + c)
    sgn = np.sign(res_)
    runs_ = 1 + int(np.sum(sgn[1:] != sgn[:-1]))
    print("  %-18s n=%2d  sign changes=%d  (random would give about %.0f)"
          % (tag, len(x), runs_ - 1, len(x) / 2))

print("\nlever arm in ln d, which is what the slope is fitted over")
for tag, cut in (("all points kept", None), ("E/p <= 1140", 1140)):
    for p in USE:
        d, u = DATA[p]
        pd_si = 0.1 * p * d
        keep = np.ones(len(d), bool) if cut is None else (u / pd_si <= cut)
        x = np.log(d[keep])
        if p == 6.0:
            print("  %-18s p=%.0f hPa  ln d from %.2f to %.2f, span %.2f"
                  % (tag, p, x.min(), x.max(), np.ptp(x)))
