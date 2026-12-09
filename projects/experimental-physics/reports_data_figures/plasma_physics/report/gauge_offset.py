"""
Tests the hypothesis that the pressure gauge reads high by a constant offset.

Motivation (independent of the breakdown data): the pump plate specifies an
ultimate pressure of 5e-2 mbar = 5 Pa = 0.05 hPa, yet the gauge would not read
below 4 hPa however far the fine valve was closed. Either the chamber leaks, or
the gauge carries a zero offset and the true pressure was lower than displayed.

The breakdown data can discriminate, because (pd)_min is fixed by the gas and the
cathode alone and must not depend on p.

Run:  python gauge_offset.py        Writes gauge_offset.json
"""

import json
import numpy as np
from scipy.optimize import minimize_scalar

N = json.load(open("report_numbers.json"))
PD_REF_HPAMM = 10 * N["pd_ref"]                  # handbook (pd)_min, 7.6 hPa.mm
USE = [5.0, 6.0, 8.0]

p = np.array(USE)
dmin = np.array([N["runs"][str(q)]["d_min"] for q in USE])
Umin = np.array([N["runs"][str(q)]["U_min"] for q in USE])
B_fit = np.array([N["runs"][str(q)]["lin_B"] for q in USE])
PUMP_ULT_HPA = 0.05
GAUGE_FLOOR = 4.0


def spread(v):
    return (v.max() - v.min()) / v.mean()


def pd_of(c):
    return (p - c) * dmin                        # c = how much the gauge reads HIGH


raw = pd_of(0.0)
r = minimize_scalar(lambda c: spread(pd_of(c)), bounds=(0.0, 4.9), method="bounded")
c = float(r.x)
cor = pd_of(c)

# the scaling exponent is the fitting criterion restated, so it is NOT independent
expo_raw = np.polyfit(np.log(p), np.log(dmin), 1)[0]
expo_cor = np.polyfit(np.log(p - c), np.log(dmin), 1)[0]

# B is an independent check, and it goes the wrong way
B_raw = Umin / (0.1 * raw)
B_cor = Umin / (0.1 * cor)
B_fit_cor = B_fit * p / (p - c)

out = {
    "pump_ultimate_hPa": PUMP_ULT_HPA, "gauge_floor_hPa": GAUGE_FLOOR,
    "floor_over_ultimate": GAUGE_FLOOR / PUMP_ULT_HPA,
    "offset": c,
    "p_true": (p - c).tolist(),
    "pd_raw": raw.tolist(), "pd_cor": cor.tolist(),
    "spread_raw_pct": 100 * spread(raw), "spread_cor_pct": 100 * spread(cor),
    "pd_raw_mean": float(raw.mean()), "pd_cor_mean": float(cor.mean()),
    "pd_ref": PD_REF_HPAMM,
    "pd_raw_ratio_lo": float(raw.min() / PD_REF_HPAMM),
    "pd_raw_ratio_hi": float(raw.max() / PD_REF_HPAMM),
    "pd_cor_ratio": float(cor.mean() / PD_REF_HPAMM),
    "expo_raw": float(expo_raw), "expo_cor": float(expo_cor),
    "B_raw_mean": float(B_raw.mean()), "B_cor_mean": float(B_cor.mean()),
    "B_fit_raw_mean": float(B_fit.mean()), "B_fit_cor_mean": float(B_fit_cor.mean()),
    "B_ref_manual": N["B_lit"], "B_ref_alt": N["constants_check"]["B_alt"],
    "B_ref_handbook": N["reference"]["B_implied"],
}

# gamma by the depth route uses only U_min, so no pressure error can touch it
A, E, BL = N["A_lit"], np.e, N["B_lit"]
K7 = Umin.mean() * A / (E * BL)
out["gamma_depth_unchanged"] = float(1.0 / (np.exp(K7) - 1.0))
# the position route does move, and lands in the literature band
K9 = A * (0.1 * cor) / E
g9 = 1.0 / (np.exp(K9) - 1.0)
out["gamma_pos_cor"] = g9.tolist()
out["gamma_pos_cor_lo"], out["gamma_pos_cor_hi"] = float(g9.min()), float(g9.max())
out["gamma_pos_raw_lo"] = min(N["runs"][str(q)]["gamma9"] for q in USE)
out["gamma_pos_raw_hi"] = max(N["runs"][str(q)]["gamma9"] for q in USE)

json.dump(out, open("gauge_offset.json", "w"), indent=2)

print("pump ultimate %.2f hPa, gauge floor %.0f hPa -> floor is %.0f times the pump limit"
      % (PUMP_ULT_HPA, GAUGE_FLOOR, out["floor_over_ultimate"]))
print("\nbest constant offset the breakdown data want: %.2f hPa" % c)
print("  (the gauge would not go below %.0f hPa)" % GAUGE_FLOOR)
print("\n%-28s %12s %12s %12s" % ("", "as read", "p - %.2f" % c, "handbook"))
print("%-28s %12.1f %12.1f %12s" % ("(pd)min spread / %", out["spread_raw_pct"],
                                    out["spread_cor_pct"], "0"))
print("%-28s %12.1f %12.1f %12.1f" % ("(pd)min mean / hPa.mm", raw.mean(), cor.mean(),
                                      PD_REF_HPAMM))
print("%-28s %12.2f %12.2f %12s" % ("  as a ratio to handbook", raw.mean() / PD_REF_HPAMM,
                                    cor.mean() / PD_REF_HPAMM, "1"))
print("%-28s %12.2f %12.2f %12s" % ("d_min exponent (theory -1)", expo_raw, expo_cor, "-1"))
print("%-28s %12.0f %12.0f %12.0f" % ("B from minima / (Pa.m)^-1", B_raw.mean(),
                                      B_cor.mean(), out["B_ref_handbook"]))
print("%-28s %12.0f %12.0f %12.0f" % ("B from linear fits", B_fit.mean(),
                                      B_fit_cor.mean(), out["B_ref_manual"]))
print("\ngamma, depth route: %.3e, unchanged (it uses only U_min)" % out["gamma_depth_unchanged"])
print("gamma, position route: %.1e to %.1e as read  ->  %.1e to %.1e corrected"
      % (out["gamma_pos_raw_lo"], out["gamma_pos_raw_hi"],
         out["gamma_pos_cor_lo"], out["gamma_pos_cor_hi"]))
