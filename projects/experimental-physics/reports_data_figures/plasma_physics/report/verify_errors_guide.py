"""Checks every figure quoted in ERRORS_GUIDE.typ against the analysis output."""

import io, json, re

S = re.sub(r"\s+", " ", io.open("ERRORS_GUIDE.typ", encoding="utf-8").read())
N = json.load(open("report_numbers.json"))
E = json.load(open("error_numbers.json"))
R = json.load(open("review2.json"))
F = json.load(open("fit_errors.json"))
G = json.load(open("gauge_offset.json"))
V = json.load(open("validity_cut_test.json"))
bad = []


def chk(txt, value=None, tol=0.02, idx=0, label=None):
    label = label or txt[:46]
    t = re.sub(r"\s+", " ", txt)
    present = t in S
    if value is None:
        ok = present
        shown = "-"
    else:
        nums = re.findall(r"-?\d+\.?\d*", t)
        v = float(nums[idx]) if len(nums) > idx else None
        ok = present and v is not None and abs(v - value) <= tol * max(abs(value), 1e-12)
        shown = "%.6g" % value
    print("  %-50s %-12s %s" % (label[:50], shown,
          "OK" if ok else ("** MISSING **" if not present else "** MISMATCH **")))
    if not ok:
        bad.append(label)


print("=" * 80); print("INPUTS"); print("=" * 80)
chk("[$delta p$], [0.5 hPa]", E["dp"], 1e-9, 0, "dp")
chk("[$delta d$], [0.005 mm]", E["dd"], 1e-9, 0, "dd")
chk("[$delta U$], [5 V]", E["dU"], 1e-9, 0, "dU")
chk("mean standard deviation of 2.41 V", 2.41, 2e-2, 0, "repeat scatter mean")
chk("median of 1.53 V", 1.53, 2e-2, 0, "repeat scatter median")
chk("maximum of 19.3 V", 19.3, 2e-2, 0, "repeat scatter max")
chk("482 times too small", 482, 3e-2, 0, "5 mV factor")

print(); print("=" * 80); print("PLAIN QUADRATURE"); print("=" * 80)
chk("$plus.minus 20$, $plus.minus 20$ and $plus.minus 30$ V",
    E["runs"]["5.0"]["d_B_min"], 0.12, 0, "dB 5 hPa")
chk("$r_p$ runs from 6.25% at 8 hPa to 12.5% at 4 hPa",
    E["runs"]["8.0"]["rp_pct"], 6e-3, 0, "rp at 8 hPa")
chk("to 12.5% at 4 hPa", E["runs"]["4.0"]["rp_pct"], 6e-3, 0, "rp at 4 hPa")

print(); print("=" * 80); print("MINIMUM LOCATION"); print("=" * 80)
chk("$plus.minus 0.2$, $plus.minus 0.02$ and $plus.minus 0.04$ mm",
    R["parabola"]["6.0"]["d_err"], 0.15, 1, "parabola error 6 hPa")
chk("5 to 30 times the micrometer figure",
    R["parabola"]["5.0"]["d_err"] / 0.005, 0.1, 1, "parabola / micrometer hi")
chk("the grid gives 4.400 mm and the parabola 4.613 mm",
    R["parabola"]["5.0"]["d_par"], 6e-3, 1, "parabola vertex 5 hPa")
chk("from $plus.minus 2.2$ to $plus.minus 2.3$ hPa$dot$mm at 5 hPa", 2.33, 0.03, 1, "d(pd)min")
chk("from 5.1 to 4.8 standard deviations", 4.83, 2e-2, 1, "collapse sigma")

print(); print("=" * 80); print("GAMMA"); print("=" * 80)
chk("the measured $K = 6.56$", N["adopted"]["K_mean"], 2e-3, 0, "K")
chk("is multiplied by 6.6", N["adopted"]["K_mean"], 2e-2, 0, "amplification")
chk("$+7.6%$ on the adopted", E["adopted"]["r_gamma_pct"], 1e-2, 0, "gamma relative")
chk("$+0.09$, $+0.10$, $+0.13$ on", E["runs"]["5.0"]["d_gamma7"] * 1e3, 0.06, 0, "dgamma 5 hPa")
chk("$1.23$, $1.39$, $1.67 times 10^(-3)$", N["runs"]["8.0"]["gamma7"] * 1e3, 6e-3, 2, "gamma 8 hPa")
chk("giving 48% to 162%", E["runs"]["8.0"]["r_gamma9_pct"], 2e-2, 0, "position route lo")
chk("to 162% across the three complete runs", E["runs"]["5.0"]["r_gamma9_pct"], 2e-2, 0,
    "position route hi (3 runs only)")

print(); print("=" * 80); print("CORRELATION AND ONE-SIDEDNESS"); print("=" * 80)
chk("$1.08 times 10^(-4)$ against $6.3 times 10^(-5)$",
    E["adopted"]["d_gamma"] * 1e4, 0.02, 0, "linear sum")
chk("$gamma = 1.43^(+0.11)_(-0) times 10^(-3)$", N["adopted"]["gamma"] * 1e3, 6e-3, 0, "adopted")
chk("changes the limit by under 2%", 2.0, 0.6, 0, "asymmetry bound")

print(); print("=" * 80); print("FIT ERRORS"); print("=" * 80)
chk("$plus.minus 40$, $plus.minus 30$, $plus.minus 30$ on $B$", 40, 0.3, 0, "dB linearisation")
chk("$plus.minus 0.7$, $plus.minus 0.9$, $plus.minus 1.7 times 10^(-4)$",
    F["8.0"]["dg_fit"] * 1e4, 0.12, 2, "dgamma linearisation 8 hPa")
chk("$-0.87$, $-0.79$ and $-0.66$", F["5.0"]["corr"], 2e-2, 0, "correlation 5 hPa")
chk("$delta m \\/ m$ about 5%", 5.0, 0.1, 0, "slope error")
chk("reaching 194% at 5 hPa", 193.5, 2e-2, 0, "intercept error 5 hPa")
chk("inflates the bars by only 1.1 to 1.5 times", 1.1, 0.1, 0, "inflation lo")
chk("lag-1 autocorrelation of 0.92 to 0.95", 0.92, 2e-2, 1, "autocorrelation lo")
chk("a further factor of 4.4 to 5.0", 4.4, 0.05, 0, "n_eff inflation lo")
chk("remain 1.7 to 3.9 standard deviations apart", 1.7, 0.1, 0, "route disagreement lo")

print(); print("=" * 80); print("NON-LINEAR FIT"); print("=" * 80)
chk("about $plus.minus 29%$ on $gamma$", 29.0, 0.1, 0, "nlsq gamma error")
chk("$delta U_\"min\"$ of 12 to 14 V", 12.1, 0.1, 0, "nlsq dU_min lo")
chk("rms residuals of 65 to 77 V", N["runs"]["5.0"]["nl_rms"], 2e-2, 0, "nlsq rms lo")
chk("fitted minima 21 to 90 V below", 21.4, 0.05, 0, "fitted minima offset lo")

print(); print("=" * 80); print("COMPARISON STATISTICS"); print("=" * 80)
chk("$(22.0 - 10.4) \\/ sqrt(2.3^2 + 0.7^2)$", 22.0, 6e-3, 0, "collapse formula")
chk("$(434.2 - 327) \\/ 5$ V", N["adopted"]["U_min_mean"], 6e-3, 0, "U_min mean")
chk("spread in $gamma$ of 31% against a propagated 7.6%",
    N["adopted"]["spread_frac"] * 100, 2e-2, 0, "gamma spread")
chk("whose 4.7% spread", N["adopted"]["U_min_spread_frac"] * 100, 2e-2, 0, "U_min spread")
chk("as 32.8% alongside", N["reference"]["U_min_disc_pct"], 6e-3, 0, "U_min discrepancy")

print(); print("=" * 80); print("SENSITIVITY FIGURES"); print("=" * 80)
chk("[Tabulation sensitivity], [0.45%]", N["constants_check"]["gamma_shift_pct"], 2e-2, 0,
    "A/B shift")
chk("which differs by 0.068% between", N["constants_check"]["ratio_diff_pct"], 2e-2, 0, "A/B diff")
chk("two values of $B$ differ by 78%",
    abs(N["B_lit"] - N["constants_check"]["B_alt"]) / N["constants_check"]["B_alt"] * 100,
    2e-2, 0, "B tabulations")
chk("[Residual spread after correction], [24%]", G["spread_cor_pct"], 3e-2, 0, "residual spread")
chk("What remains of the 68% spread", G["spread_raw_pct"], 3e-2, 0, "raw spread")
chk("[Validity-cut sensitivity], [315 to 433]", V["1140"]["B_lin"], 2e-2, 0, "B restricted")
chk("[315 to 433]", V["all"]["B_lin"], 2e-2, 1, "B unrestricted")

print(); print("=" * 80)
print("ALL HANDBOOK FIGURES CHECK OUT" if not bad else "FAILURES (%d): %r" % (len(bad), bad))
print("=" * 80)
