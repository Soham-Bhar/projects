"""
Paschen curve analysis - non-linear least-squares fit of Eq. (6) of the lab manual.

Everything else in this experiment is done with live formulas in data_plasma.xlsx.
This script exists only for the part Excel cannot do: a two-parameter non-linear
least-squares fit of the Paschen function to each pressure data set.

Model (manual Eq. 6), with pd in Pa.m:

    U_br = B*(pd) / ln( A*(pd) / K ),      K = ln(1/gamma + 1)

Direct fitting in (B, K) is badly conditioned: the model has a pole where
A*pd = K.  We therefore fit the algebraically identical, well-behaved form

    U_br = U_min * x / (1 + ln x),         x = (pd)/(pd)_min

obtained by substituting the manual's Eq. (7) and Eq. (9),

    (pd)_min = e*K/A        U_min = e*(B/A)*K = B*(pd)_min

so that the fitted parameters are the two directly observable quantities
U_min and (pd)_min.  B and gamma are then recovered as

    B     = U_min / (pd)_min
    K     = A*(pd)_min / e
    gamma = 1 / (exp(K) - 1)

Run:  python paschen_fit.py
Writes paschen_fit_results.json next to this script.
"""

import json
import numpy as np
import openpyxl
from scipy.optimize import curve_fit

XLSX   = "data_plasma.xlsx"
A_LIT  = 20.0     # (Pa.m)^-1, air, Table 1 of the manual
B_LIT  = 487.0    # (Pa.m)^-1, air, Table 1 of the manual
EP_MAX = 1140.0   # V/(Pa.m); above this Eq. (4) is stated to be invalid
E      = np.e

# (pressure/hPa, sheet columns holding the repeat readings, sheet rows, gap list)
# d is read from column A except for the 4 hPa run, whose gaps are listed explicitly.
RUNS = [
    (6.0, [3, 4, 5, 6],  range(5, 34),  None),
    (8.0, [9, 10, 11],   range(5, 34),  None),
    (5.0, [14, 15, 16],  range(9, 34),  None),
    (4.0, [19, 20, 21],  range(24, 34), [2.9, 3.0, 3.1, 3.4, 3.7, 4.0, 4.4, 4.8, 5.2, 5.6]),
]


def read_run(ws, cols, rows, gaps):
    """Return (d/mm, U_avg/V) for one pressure run, skipping blank rows."""
    d, u = [], []
    for i, r in enumerate(rows):
        vals = [ws.cell(r, c).value for c in cols]
        vals = [v for v in vals if isinstance(v, (int, float))]
        if not vals:
            continue
        d.append(gaps[i] if gaps else ws.cell(r, 1).value)
        u.append(sum(vals) / len(vals))
    return np.array(d, float), np.array(u, float)


def paschen(pd, u_min, pd_min):
    """Paschen function, clamped just right of the pole at x = 1/e."""
    x = np.maximum(np.asarray(pd, float) / pd_min, 1.0 / E + 1e-6)
    return u_min * x / (1.0 + np.log(x))


def fit(pd, u):
    """Least squares on U, tried from several starts to avoid local minima."""
    best = None
    for p0 in [(430, 0.8), (450, 1.5), (500, 2.2), (550, 3.0), (600, 1.0)]:
        try:
            popt, _ = curve_fit(paschen, pd, u, p0=p0,
                                bounds=([150, 0.05], [1500, 12]), maxfev=300000)
        except Exception:
            continue
        ssr = ((u - paschen(pd, *popt)) ** 2).sum()
        if best is None or ssr < best[0]:
            best = (ssr, popt)
    ssr, (u_min, pd_min) = best
    return u_min, pd_min, np.sqrt(ssr / len(u))


def derived(u_min, pd_min):
    k = A_LIT * pd_min / E
    return {"B": u_min / pd_min, "K": k, "gamma": 1.0 / (np.exp(k) - 1.0)}


def main():
    ws = openpyxl.load_workbook(XLSX, data_only=False)["Sheet1"]
    results = {"A_lit": A_LIT, "B_lit": B_LIT, "Ep_max": EP_MAX, "runs": {}}

    for p, cols, rows, gaps in RUNS:
        d, u = read_run(ws, cols, rows, gaps)
        pd = 0.1 * p * d                     # hPa.mm -> Pa.m
        keep = u / pd <= EP_MAX              # Eq. (4) validity window

        u_min, pd_min, rms = fit(pd[keep], u[keep])
        entry = {"p": p, "n_total": len(d), "n_fit": int(keep.sum()),
                 "d_min_fit": float(d[keep][0]), "U_min": u_min,
                 "pd_min": pd_min, "rms": rms, **derived(u_min, pd_min)}

        i = int(np.argmin(u))                # measured minimum, for comparison
        entry["U_min_obs"]  = float(u[i])
        entry["d_min_obs"]  = float(d[i])
        entry["pd_min_obs"] = float(0.1 * p * d[i])

        # how far the fitted gamma moves if the left-hand cut is changed
        entry["sensitivity"] = []
        for cut in (1140, 900, 700, 600, 500, 400):
            m = u / pd <= cut
            if m.sum() < 5:
                continue
            um, pm, rr = fit(pd[m], u[m])
            entry["sensitivity"].append({"cut": cut, "n": int(m.sum()),
                                         "U_min": um, "pd_min": pm,
                                         "rms": rr, **derived(um, pm)})
        results["runs"][str(p)] = entry

    with open("paschen_fit_results.json", "w") as f:
        json.dump(results, f, indent=2)

    hdr = f"{'p/hPa':>6} {'n':>3} {'U_min/V':>8} {'(pd)min':>9} {'B':>7} {'K':>7} {'gamma':>10} {'RMS/V':>7}"
    print("Fit of Eq. (6) over the region where Eq. (4) holds (E/p <= 1140 V/(Pa.m))\n")
    print(hdr); print("-" * len(hdr))
    for k, r in results["runs"].items():
        print(f"{r['p']:6.0f} {r['n_fit']:3d} {r['U_min']:8.1f} {r['pd_min']:9.3f} "
              f"{r['B']:7.1f} {r['K']:7.3f} {r['gamma']:10.2e} {r['rms']:7.2f}")
    print("\nWrote paschen_fit_results.json")


if __name__ == "__main__":
    main()
