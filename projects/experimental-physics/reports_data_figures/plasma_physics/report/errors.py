"""
Error propagation for the Paschen-curve experiment.

Three instrumental uncertainties, treated as independent and combined in
quadrature. Statistical/fit uncertainties are deliberately excluded.

    dp = 50 Pa  = 0.5 hPa     pressure gauge, reads on a hPa scale
    dd = 0.005 mm             half the least count of the micrometer
    dU = 5 V                  overshoot from ramping the voltage too fast
                              (ONE-SIDED and positive, see note below)

Convention for the one-sided term. Its MAGNITUDE enters the quadrature sums below
exactly like the other two. Its SIGN is carried separately, because a ramp that is
too fast can only raise a reading, never lower it:

  * B and E/p   dU meets dp and dd in quadrature, but dp is an order of magnitude
                larger, so the upper and lower limits differ by under 2% of the
                error itself. These are quoted symmetrically.
  * gamma, depth route    dU is the ONLY input (A and B are exact), so no quadrature
                occurs at all and r_gamma = (1+gamma) K r_U is quoted one-sided,
                gamma = gamma_meas (+d_gamma, -0), since gamma falls as U_min rises.
  * gamma, position route dU does not enter; dp and dd are symmetric, so is the result.
  * adopted gamma   the three per-pressure d_gamma are averaged LINEARLY, not in
                quadrature, because the same ramp bias acts on every run with the
                same sign (see dg_ad below).

Derived quantities and their partial-derivative forms, with r_x = dx/x:

    pd        = p d                       r = sqrt(rp^2 + rd^2)
    E/p       = U / (0.1 p d)             r = sqrt(rU^2 + rp^2 + rd^2)
    B         = U_min / (pd)_min          r = sqrt(rU^2 + rp^2 + rd^2)
    K (Eq.7)  = U_min A / (e B_lit)       r = rU                (A, B exact)
    K (Eq.9)  = A (pd)_min / e            r = sqrt(rp^2 + rd^2)
    gamma     = 1/(e^K - 1)               dgamma/dK = -gamma(1+gamma)
                                          so  r_gamma = (1+gamma) K r_K

Run:  python errors.py        Writes error_numbers.json
"""

import json
import numpy as np
import openpyxl

XLSX = "../data_plasma.xlsx"
A_LIT, B_LIT, E = 20.0, 487.0, np.e
U_REF = 327.0

DP = 0.5       # hPa
DD = 0.005     # mm
DU = 5.0       # V, one-sided positive

RUNS = {4.0: (["S", "T", "U"], range(24, 34),
              [2.9, 3.0, 3.1, 3.4, 3.7, 4.0, 4.4, 4.8, 5.2, 5.6]),
        5.0: (["N", "O", "P"], range(9, 34), None),
        6.0: (["C", "D", "E", "F"], range(5, 34), None),
        8.0: (["I", "J", "K"], range(5, 34), None)}


def load():
    ws = openpyxl.load_workbook(XLSX)["Sheet1"]
    out = {}
    for p, (cols, rows, gaps) in RUNS.items():
        d, u = [], []
        for i, r in enumerate(rows):
            v = [ws["%s%d" % (c, r)].value for c in cols]
            v = [x for x in v if isinstance(x, (int, float))]
            if not v:
                continue
            d.append(gaps[i] if gaps else ws["A%d" % r].value)
            u.append(sum(v) / len(v))
        out[p] = (np.array(d, float), np.array(u, float))
    return out


DATA = load()
N = {"dp": DP, "dd": DD, "dU": DU, "runs": {}}
use = [5.0, 6.0, 8.0]

for p in sorted(DATA):
    d, u = DATA[p]
    i = int(np.argmin(u))
    Umin, dmin = u[i], d[i]
    pdmin = p * dmin                 # hPa.mm
    pdmin_SI = 0.1 * pdmin           # Pa.m

    rp, rd, rU = DP / p, DD / dmin, DU / Umin
    r_pd = np.hypot(rp, rd)
    r_B = np.sqrt(rU ** 2 + rp ** 2 + rd ** 2)

    K7 = Umin * A_LIT / (E * B_LIT)
    g7 = 1.0 / (np.exp(K7) - 1.0)
    rg7 = (1 + g7) * K7 * rU                      # relative error on gamma

    K9 = A_LIT * pdmin_SI / E
    g9 = 1.0 / (np.exp(K9) - 1.0)
    rg9 = (1 + g9) * K9 * r_pd

    B_min = Umin / pdmin_SI

    N["runs"][str(p)] = {
        "p": p, "U_min": Umin, "d_min": dmin,
        "rp_pct": 100 * rp, "rd_pct": 100 * rd, "rU_pct": 100 * rU,
        "pd_min": pdmin, "d_pd_min": pdmin * r_pd, "r_pd_pct": 100 * r_pd,
        "B_min": B_min, "d_B_min": B_min * r_B, "r_B_pct": 100 * r_B,
        "K7": K7, "gamma7": g7, "d_gamma7": g7 * rg7, "r_gamma7_pct": 100 * rg7,
        "K9": K9, "gamma9": g9, "d_gamma9": g9 * rg9, "r_gamma9_pct": 100 * rg9,
    }

# adopted gamma: mean of the depth route over 5, 6, 8 hPa
g7s = np.array([N["runs"][str(p)]["gamma7"] for p in use])
dg7s = np.array([N["runs"][str(p)]["d_gamma7"] for p in use])
Ums = np.array([N["runs"][str(p)]["U_min"] for p in use])
g_ad = g7s.mean()
# dU is systematic: the same ramp-rate bias acts on all three runs with the same
# sign, so the errors are fully correlated and add linearly, not in quadrature.
dg_ad = dg7s.mean()
spread = (g7s.max() - g7s.min()) / g_ad
N["adopted"] = {
    "gamma": g_ad, "d_gamma": dg_ad, "r_gamma_pct": 100 * dg_ad / g_ad,
    "spread_pct": 100 * spread,
    "ratio_spread_to_propagated": spread / (dg_ad / g_ad),
    "U_min_mean": Ums.mean(), "d_U_min": DU,
    "U_excess_V": Ums.mean() - U_REF,
    "U_excess_sigma": (Ums.mean() - U_REF) / DU,
}

# does the pressure error explain the failure of (pd)min to be constant?
a, b = N["runs"]["5.0"], N["runs"]["8.0"]
diff = a["pd_min"] - b["pd_min"]
sig = np.hypot(a["d_pd_min"], b["d_pd_min"])
N["collapse"] = {
    "pd_min_5": a["pd_min"], "d_5": a["d_pd_min"],
    "pd_min_8": b["pd_min"], "d_8": b["d_pd_min"],
    "diff": diff, "sigma": sig, "n_sigma": diff / sig,
    "p_offset_needed": 3.74, "p_offset_in_dp": 3.74 / DP,
    "d_offset_needed": 3.87, "d_offset_in_dd": 3.87 / DD,
}

# what if dU were 5 V rather than 5 mV?
alt = {}
for dU_alt in (0.5, 2.41, 5.0):
    rU = dU_alt / Ums.mean()
    K = Ums.mean() * A_LIT / (E * B_LIT)
    g = 1.0 / (np.exp(K) - 1.0)
    alt["%g" % dU_alt] = {"r_gamma_pct": 100 * (1 + g) * K * rU,
                          "d_gamma": g * (1 + g) * K * rU}
N["dU_sensitivity"] = alt

json.dump(N, open("error_numbers.json", "w"), indent=2)

print("input relative errors at each minimum")
print("%5s %9s %9s %11s" % ("p/hPa", "dp/p %", "dd/d %", "dU/U %"))
for p in sorted(DATA):
    r = N["runs"][str(p)]
    print("%5.0f %9.2f %9.3f %11.2e" % (p, r["rp_pct"], r["rd_pct"], r["rU_pct"]))

print("\npropagated results")
print("%5s %22s %24s %26s" % ("p/hPa", "(pd)min / hPa.mm", "B / (Pa.m)^-1", "gamma (depth route)"))
for p in sorted(DATA):
    r = N["runs"][str(p)]
    print("%5.0f %14.2f +- %-5.2f %16.1f +- %-5.1f %14.4e +- %.1e"
          % (p, r["pd_min"], r["d_pd_min"], r["B_min"], r["d_B_min"],
             r["gamma7"], r["d_gamma7"]))

ad = N["adopted"]
print("\nadopted gamma = %.4e +- %.1e  (%.4f%% propagated)"
      % (ad["gamma"], ad["d_gamma"], ad["r_gamma_pct"]))
print("observed spread across the three pressures = %.1f%%" % ad["spread_pct"])
print("  -> the spread is %.0f times the propagated uncertainty" % ad["ratio_spread_to_propagated"])
print("U_min mean %.1f V exceeds the handbook %.0f V by %.1f V = %.0f sigma on dU = %g V"
      % (ad["U_min_mean"], U_REF, ad["U_excess_V"], ad["U_excess_sigma"], DU))

c = N["collapse"]
print("\ndoes dp explain the failure to collapse?")
print("  (pd)min = %.2f +- %.2f (5 hPa) vs %.2f +- %.2f (8 hPa)"
      % (c["pd_min_5"], c["d_5"], c["pd_min_8"], c["d_8"]))
print("  difference %.2f +- %.2f hPa.mm = %.1f sigma  -> not explained by the gauge"
      % (c["diff"], c["sigma"], c["n_sigma"]))
print("  the %.2f hPa offset that would be needed is %.1f times dp"
      % (c["p_offset_needed"], c["p_offset_in_dp"]))
print("  the %.2f mm gap offset is %.0f times dd" % (c["d_offset_needed"], c["d_offset_in_dd"]))

print("\nif dU were larger:")
for k, v in N["dU_sensitivity"].items():
    print("  dU = %-6s V  ->  gamma uncertainty %.3f%%" % (k, v["r_gamma_pct"]))

# how large would the one-sided overshoot have to be to close the gap to the
# two reference values? gamma = 1/(e^K - 1) with K proportional to U_min.
Um = Ums.mean()
need = {}
for name, g_ref in (("low", 3.7423852410070845e-03), ("high", 7.203897297713933e-03)):
    K_ref = np.log(1.0 / g_ref + 1.0)
    U_needed = K_ref * E * B_LIT / A_LIT
    need[name] = {"gamma_ref": g_ref, "K_ref": K_ref,
                  "U_needed": U_needed, "overshoot": Um - U_needed}
N["overshoot_needed"] = need
json.dump(N, open("error_numbers.json", "w"), indent=2)
print("")
print("overshoot that would be needed to reach the reference bracket")
for k, v in need.items():
    print("  gamma_ref %.2e  ->  U_min would have to be %.1f V, an overshoot of %.1f V"
          % (v["gamma_ref"], v["U_needed"], v["overshoot"]))
print("  quoted dU is %g V, so the ramp bias is %.0f to %.0f times too small"
      % (DU, need["low"]["overshoot"] / DU, need["high"]["overshoot"] / DU))
