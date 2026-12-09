"""
Step 5 - dump every intermediate value behind every uncertainty in the report.

Produces analysis/results/ERROR_TRACE.txt, which is the numerical backing for
METHODS.typ. Nothing here recomputes anything differently from steps 2 to 4; it
prints the quantities those scripts calculate internally so each one can be
checked by hand.
"""
import glob
import sys
from math import asin, cos, degrees, radians, sin, sqrt, tan
from pathlib import Path
from statistics import mean, stdev

sys.path.insert(0, str(Path(__file__).parent))
from constants import (C_LIGHT, D_NACL, E_CHARGE, EDGE_N_SIDE, HC_OVER_E, H_PLANCK,
                       K_EDGE_PM, MO_KA, MO_KB, N_BACKGROUND, ONSET_MIN_COUNTS,
                       ONSET_N_FIT, ONSET_N_FIT_BY_VOLTAGE, ONSET_OVERRIDE,
                       R_INF, Z_NUMBER)
from excel_io import ROOT, column, count_runs, label_value, lambdas, n_data_rows, open_wb, read_spectra

OUT = ROOT / "analysis" / "results" / "ERROR_TRACE.txt"
buf = []


def w(line=""):
    buf.append(line)
    print(line)


def rule(title):
    w()
    w("=" * 78)
    w(title)
    w("=" * 78)


# ───────────────────────────────────────────────────── Experiment 1(i)
rule("EXPERIMENT 1(i)  d-spacing: sigma(beta) from repeat scans -> delta_d")

wb = open_wb("exp1_full_runs.xlsx")
ws = wb["data"]
beta, runs, mean_spec = read_spectra(ws, count_runs(ws))
LIT = {"K-alpha": MO_KA, "K-beta": MO_KB}
PLAN = [("K-beta", 1), ("K-alpha", 1), ("K-beta", 2),
        ("K-alpha", 2), ("K-beta", 3), ("K-alpha", 3)]


def refine(rate, centre, half=0.45):
    idx = [i for i, b in enumerate(beta) if abs(b - centre) <= half]
    i = max(idx, key=lambda k: rate[k])
    y0, y1, y2 = rate[i - 1], rate[i], rate[i + 1]
    den = y0 - 2 * y1 + y2
    shift = 0.5 * (y0 - y2) / den if den else 0.0
    return beta[i], (y0, y1, y2), shift, beta[i] + shift * (beta[1] - beta[0])


w("Peak refinement, three points around the maximum:")
w("    beta_peak = beta_i + 0.5 (y_-1 - y_+1) / (y_-1 - 2 y_0 + y_+1) * d(beta)")
w("sigma(beta) = sample standard deviation of beta_peak over the 3 scans (n-1 weighting)")
w("delta_d     = d * cot(beta) * sigma(beta)   [sigma in radians]")
w()
dvals = []
for line, order in PLAN:
    th = degrees(asin(order * LIT[line] / (2 * D_NACL)))
    b_mean = refine(mean_spec, th)[3]
    per = [refine(r, b_mean)[3] for r in runs]
    sd = stdev(per)
    d_meas = order * LIT[line] / (2 * sin(radians(b_mean)))
    cot = 1.0 / tan(radians(b_mean))
    dd = d_meas * cot * radians(sd)
    dvals.append((d_meas, dd))
    w("%-8s n=%d" % (line, order))
    w("   per-scan beta      : %s" % "  ".join("%.4f" % v for v in per))
    w("   mean beta          : %.4f deg      sigma(beta) = %.4f deg = %.3e rad"
      % (b_mean, sd, radians(sd)))
    w("   lambda_lit         : %.2f pm" % LIT[line])
    w("   d = n lam / 2sin b : %d x %.2f / (2 sin %.4f) = %.3f pm" % (order, LIT[line], b_mean, d_meas))
    w("   cot(beta)          : %.4f" % cot)
    w("   delta_d            : %.3f x %.4f x %.3e = %.4f pm" % (d_meas, cot, radians(sd), dd))
    w()
dm = sum(v for v, _ in dvals) / len(dvals)
dme = sqrt(sum(e ** 2 for _, e in dvals)) / len(dvals)
w("Combination over the six reflections (independent, so quadrature then / N):")
w("   d_mean   = (%s) / 6 = %.3f pm" % (" + ".join("%.2f" % v for v, _ in dvals), dm))
w("   delta_d  = sqrt(%s) / 6" % (" + ".join("%.4f^2" % e for _, e in dvals)))
w("            = sqrt(%.6f) / 6 = %.4f / 6 = %.4f pm"
  % (sum(e ** 2 for _, e in dvals), sqrt(sum(e ** 2 for _, e in dvals)), dme))
w("   REPORTED : d = %.2f +- %.2f pm" % (dm, dme))

# ───────────────────────────────────────────────────── Experiment 1(ii)
rule("EXPERIMENT 1(ii)  lambda_min: straight-line fit error")

wb = open_wb("exp1_short_runs.xlsx")
sheets = [s for s in wb.sheetnames if s.endswith("kV")]


def ols_full(xs, ys):
    n = len(xs)
    xbar = sum(xs) / n
    sxx = sum((x - xbar) ** 2 for x in xs)
    sxy = sum((x - xbar) * y for x, y in zip(xs, ys))
    m = sxy / sxx
    c = sum(ys) / n - m * xbar
    res = [y - m * x - c for x, y in zip(xs, ys)]
    s2 = sum(r * r for r in res) / (n - 2)
    return dict(n=n, xbar=xbar, sxx=sxx, m=m, c=c, res=res, s2=s2,
                var_m=s2 / sxx, var_c=s2 * (1.0 / n + xbar * xbar / sxx),
                cov=-s2 * xbar / sxx)


store = []
for name in sheets:
    sh = wb[name]
    nr = count_runs(sh)
    b, rr, mn = read_spectra(sh, nr)
    lam = lambdas(b)
    U = label_value(sh, "U / kV")
    dt = label_value(sh, "dt / s per angular step")
    ov = ONSET_OVERRIDE.get(int(U), {})
    n_bg = ov.get("n_bg", N_BACKGROUND)
    bg = sum(mn[:n_bg]) / n_bg
    net = [v - bg for v in mn]
    thr = ONSET_MIN_COUNTS / dt
    mf = ov.get("min_fit_lam")
    first = next(i for i, v in enumerate(net)
                 if v > thr and (mf is None or lam[i] >= mf))
    n_fit = ONSET_N_FIT_BY_VOLTAGE.get(int(U), ONSET_N_FIT)
    idx = list(range(first, first + n_fit))
    xs = [lam[i] for i in idx]
    ys = [net[i] for i in idx]
    f = ols_full(xs, ys)
    lmin = -f["c"] / f["m"]
    dl_dc = -1.0 / f["m"]
    dl_dm = f["c"] / f["m"] ** 2
    var_l = dl_dc ** 2 * f["var_c"] + dl_dm ** 2 * f["var_m"] + 2 * dl_dc * dl_dm * f["cov"]
    store.append(dict(U=U, dt=dt, bg=bg, thr=thr, xs=xs, ys=ys, f=f,
                      lmin=lmin, dl=sqrt(var_l), var_l=var_l,
                      dl_dc=dl_dc, dl_dm=dl_dm))

ex = next(s for s in store if s["U"] == 35)
w("Point selection (identical at every voltage):")
w("  1. average the %d repeat scans point by point" % count_runs(wb[sheets[0]]))
w("  2. background b = mean of the first N_BG points of that average (5, or 4 at 28 kV)")
w("  3. net(i) = mean(i) - b")
w("  4. threshold = %d counts / dwell time  ->  a point qualifies if net > threshold"
  % ONSET_MIN_COUNTS)
w("  5. take the FIRST qualifying index and the next N_FIT-1 points after it,")
w("     with N_FIT chosen per voltage from the peak of lambda_min against N (5 to 7)")
w("  6. ordinary least squares through those points; lambda_min = -c/m")
w()
w("WORKED EXAMPLE, U = 35 kV (dt = %.0f s, so threshold = %d/%.0f = %.2f /s, background = %.3f /s)"
  % (ex["dt"], ONSET_MIN_COUNTS, ex["dt"], ex["thr"], ex["bg"]))
w("   fitted points (lambda / pm, net rate / s^-1):")
for x, y in zip(ex["xs"], ex["ys"]):
    w("       %8.4f   %10.4f" % (x, y))
f = ex["f"]
w("   n = %d,  xbar = %.4f,  Sxx = sum (x - xbar)^2 = %.4f" % (f["n"], f["xbar"], f["sxx"]))
w("   m = %.4f /s/pm      c = %.4f /s" % (f["m"], f["c"]))
w("   residuals: %s" % "  ".join("%+.4f" % r for r in f["res"]))
w("   s^2 = sum(res^2)/(n-2) = %.4f/%d = %.4f" % (sum(r * r for r in f["res"]), f["n"] - 2, f["s2"]))
w("   var(m) = s^2/Sxx                     = %.4f/%.4f = %.6f" % (f["s2"], f["sxx"], f["var_m"]))
w("   var(c) = s^2 (1/n + xbar^2/Sxx)      = %.6f" % f["var_c"])
w("   cov    = -s^2 xbar/Sxx               = %.6f" % f["cov"])
w("   lambda_min = -c/m = -(%.4f)/(%.4f) = %.4f pm" % (f["c"], f["m"], ex["lmin"]))
w("   d(lam)/dc = -1/m   = %.6f" % ex["dl_dc"])
w("   d(lam)/dm = c/m^2  = %.6f" % ex["dl_dm"])
w("   var(lam) = (%.6f)^2(%.6f) + (%.6f)^2(%.6f) + 2(%.6f)(%.6f)(%.6f)"
  % (ex["dl_dc"], f["var_c"], ex["dl_dm"], f["var_m"], ex["dl_dc"], ex["dl_dm"], f["cov"]))
w("            = %.6f    ->  delta_lambda_min = %.4f pm" % (ex["var_l"], ex["dl"]))
w()
w("ALL TEN VOLTAGES")
w("  %-6s %-8s %-10s %-12s %-12s %-10s %s" % ("U/kV", "dt/s", "bg /s", "first lam", "m /s/pm", "lam_min", "delta"))
for s_ in store:
    w("  %-6.0f %-8.0f %-10.3f %-12.2f %-12.3f %-10.3f %.3f"
      % (s_["U"], s_["dt"], s_["bg"], s_["xs"][0], s_["f"]["m"], s_["lmin"], s_["dl"]))

rule("EXPERIMENT 1(ii)  Duane-Hunt fit -> A -> h")
xs = [1.0 / s_["U"] for s_ in store]
ys = [s_["lmin"] for s_ in store]
dys = [s_["dl"] for s_ in store]
sxx = sum(x * x for x in xs)
sxy = sum(x * y for x, y in zip(xs, ys))
A = sxy / sxx
terms = [(x * dy) ** 2 for x, dy in zip(xs, dys)]
dA = sqrt(sum(terms)) / sxx
w("Through-origin estimator:  A = sum(x y) / sum(x^2),  x = 1/U,  y = lambda_min")
w("  %-8s %-12s %-12s %-12s %-14s %s" % ("U/kV", "x = 1/U", "y /pm", "dy /pm", "x*y", "(x*dy)^2"))
for s_, x, y, dy, t in zip(store, xs, ys, dys, terms):
    w("  %-8.0f %-12.6f %-12.3f %-12.3f %-14.6f %.3e" % (s_["U"], x, y, dy, x * y, t))
w("  sum(x^2)   = %.8f" % sxx)
w("  sum(x y)   = %.6f" % sxy)
w("  A          = %.6f / %.8f = %.3f pm kV" % (sxy, sxx, A))
w("  route 1, propagating the per-point errors:")
w("  dA_prop    = sqrt(sum (x dy)^2) / sum(x^2) = sqrt(%.3e)/%.8f = %.4f pm kV"
  % (sum(terms), sxx, dA))
resid = [y - A * x for x, y in zip(xs, ys)]
sum_r2 = sum(r * r for r in resid)
s2 = sum_r2 / (len(xs) - 1)
dA_scat = sqrt(s2 / sxx)
w()
w("  route 2, from the scatter of the ten points about the fitted line:")
w("  %-8s %-12s %-12s %s" % ("U/kV", "y /pm", "A*x /pm", "r = y - A x"))
for s_, x, y, r in zip(store, xs, ys, resid):
    w("  %-8.0f %-12.3f %-12.3f %+.4f" % (s_["U"], y, A * x, r))
w("  sum r^2    = %.6f" % sum_r2)
w("  s^2        = %.6f / (%d - 1) = %.7f pm^2" % (sum_r2, len(xs), s2))
w("  dA_scatter = sqrt(%.7f / %.8f) = %.4f pm kV" % (s2, sxx, dA_scat))
w("  ratio      = %.4f / %.4f = %.1f   ->  chi2/dof = %.0f"
  % (dA_scat, dA, dA_scat / dA, (dA_scat / dA) ** 2))
w("  dA_scatter is the figure carried forward; the per-point errors account for")
w("  only 1/%.0f of the spread actually present." % ((dA_scat / dA) ** 2))
h = A * 1e-9 * E_CHARGE / C_LIGHT
dh = dA_scat * 1e-9 * E_CHARGE / C_LIGHT
dh_prop = dA * 1e-9 * E_CHARGE / C_LIGHT
w()
w("  h  = A x 1e-9 x e / c = %.3f x 1e-9 x %.9e / %.0f = %.6e J s" % (A, E_CHARGE, C_LIGHT, h))
w("  dh = dA_scatter x 1e-9 x e / c = %.6e J s" % dh)
w("  REPORTED: h = (%.3f +- %.3f)e-34 J s   (%.2f sigma from the defined value)"
  % (h / 1e-34, dh / 1e-34, abs(h - H_PLANCK) / dh))
w("  route 1 would give +- %.4f e-34, i.e. %.1f sigma, which is why it is not used."
  % (dh_prop / 1e-34, abs(h - H_PLANCK) / dh_prop))
wsum = sum(x * x / (dy * dy) for x, dy in zip(xs, dys))
A_w = sum(x * y / (dy * dy) for x, y, dy in zip(xs, ys, dys)) / wsum
h_w = A_w * 1e-9 * E_CHARGE / C_LIGHT
w("  estimator sensitivity: weighting by 1/dy^2 gives A = %.1f pm kV, h = %.4fe-34 (%+.2f %%)"
  % (A_w, h_w / 1e-34, 100 * (h_w - H_PLANCK) / H_PLANCK))
w("  the unweighted A = %.1f pm kV, h = %.4fe-34 (%+.2f %%) is the one reported."
  % (A, h / 1e-34, 100 * (h - H_PLANCK) / H_PLANCK))

# ───────────────────────────────────────────────────── Experiment 2
rule("EXPERIMENT 2  transmission, K edges, and the Moseley fit")

wb = open_wb("exp2_transmission.xlsx")
ref = wb["references"]
n = n_data_rows(ref)
b0 = column(ref, 1, 2, n)
lam0 = lambdas(b0)
ref1 = column(ref, 3, 2, n)
ref2 = column(ref, 4, 2, n)
raw5 = [column(ref, 5 + j, 2, n) for j in range(3)]
raw5m = [sum(v) / 3 for v in zip(*raw5)]
REFS = {"Zr": ("ref2", ref2), "In": ("ref1", ref1), "Mo": ("raw5 mean", raw5m), "Ag": ("raw5 mean", raw5m)}

w("Reference pairing (the tube output drifted ~10 per cent between blocks):")
for el, (nm, _) in REFS.items():
    w("   %-3s divided by %s" % (el, nm))
w()
w("Edge rule:")
w("  1. T(i) = mean of the foil's repeat scans / the paired reference, point by point")
w("  2. j = index of the LARGEST single forward step T(i+1) - T(i), over the whole scan")
w("  3. T_lo = mean of the %d points ending at j;  T_hi = mean of the %d points starting at j+1"
  % (EDGE_N_SIDE, EDGE_N_SIDE))
w("  4. T_half = (T_lo + T_hi)/2")
w("  5. walk forward from j to the first k with T(k+1) >= T_half, then interpolate linearly:")
w("     lambda_K = lam(k) + (T_half - T(k)) (lam(k+1) - lam(k)) / (T(k+1) - T(k))")
w("  6. sigma(lambda_K) = sample sd of lambda_K computed separately for each repeat scan")
w()


def edge_full(T):
    steps = [T[i + 1] - T[i] for i in range(len(T) - 1)]
    j = max(range(len(steps)), key=lambda i: steps[i])
    lo_i = list(range(max(0, j - EDGE_N_SIDE + 1), j + 1))
    hi_i = list(range(j + 1, min(j + 1 + EDGE_N_SIDE, len(T))))
    lo = sum(T[i] for i in lo_i) / len(lo_i)
    hi = sum(T[i] for i in hi_i) / len(hi_i)
    half = 0.5 * (lo + hi)
    k = j
    while k + 1 < len(T) and T[k + 1] < half:
        k += 1
    lk = lam0[k] + (half - T[k]) * (lam0[k + 1] - lam0[k]) / (T[k + 1] - T[k])
    return dict(j=j, lo_i=lo_i, hi_i=hi_i, lo=lo, hi=hi, half=half, k=k, lamK=lk)


edges = {}
for el in ("Zr", "Mo", "Ag", "In"):
    sh = wb[el]
    nr = count_runs(sh)
    rs = [column(sh, 3 + q, 2, n) for q in range(nr)]
    refv = REFS[el][1]
    Tm = [sum(v) / nr / x if x else 0.0 for v, x in zip(zip(*rs), refv)]
    e = edge_full(Tm)
    per = [edge_full([a / x if x else 0.0 for a, x in zip(r, refv)])["lamK"] for r in rs]
    e["per"] = per
    e["sd"] = stdev(per)
    edges[el] = e

ex = edges["Ag"]
w("WORKED EXAMPLE, Ag foil")
w("   steepest step between lam = %.2f and %.2f pm (index j = %d)"
  % (lam0[ex["j"]], lam0[ex["j"] + 1], ex["j"]))
sh = wb["Ag"]
nr = count_runs(sh)
rs = [column(sh, 3 + q, 2, n) for q in range(nr)]
Tm = [sum(v) / nr / x if x else 0.0 for v, x in zip(zip(*rs), raw5m)]
w("   T around the edge:")
for i in range(ex["j"] - 3, ex["j"] + 5):
    tag = ""
    if i in ex["lo_i"]:
        tag = "  <- T_lo"
    if i in ex["hi_i"]:
        tag = "  <- T_hi"
    if i == ex["k"]:
        tag += "  <- k"
    w("       lam = %6.2f   T = %.4f%s" % (lam0[i], Tm[i], tag))
w("   T_lo   = %.4f      T_hi = %.4f      T_half = %.4f" % (ex["lo"], ex["hi"], ex["half"]))
w("   crossing between lam(%d) = %.2f (T = %.4f) and lam(%d) = %.2f (T = %.4f)"
  % (ex["k"], lam0[ex["k"]], Tm[ex["k"]], ex["k"] + 1, lam0[ex["k"] + 1], Tm[ex["k"] + 1]))
w("   lambda_K = %.2f + (%.4f - %.4f)(%.2f - %.2f)/(%.4f - %.4f) = %.3f pm"
  % (lam0[ex["k"]], ex["half"], Tm[ex["k"]], lam0[ex["k"] + 1], lam0[ex["k"]],
     Tm[ex["k"] + 1], Tm[ex["k"]], ex["lamK"]))
w("   per-scan lambda_K: %s" % "  ".join("%.3f" % v for v in ex["per"]))
w("   sigma(lambda_K) = %.3f pm" % ex["sd"])
w()
w("ALL FOUR FOILS")
w("  %-4s %-10s %-10s %-10s %-24s %s" % ("foil", "T_lo", "T_hi", "T_half", "per-scan lambda_K", "sd"))
for el in ("Zr", "Mo", "Ag", "In"):
    e = edges[el]
    w("  %-4s %-10.4f %-10.4f %-10.4f %-24s %.3f"
      % (el, e["lo"], e["hi"], e["half"], " ".join("%.2f" % v for v in e["per"]), e["sd"]))

rule("EXPERIMENT 2  Moseley fit -> R and sigma_K")
order = ["Zr", "Mo", "Ag", "In"]
Z = [float(Z_NUMBER[e]) for e in order]
y = [sqrt(1.0 / (edges[e]["lamK"] * 1e-12)) for e in order]
dy = [0.5 * (edges[e]["lamK"] * 1e-12) ** -1.5 * (edges[e]["sd"] * 1e-12) for e in order]
nn = len(Z)
zbar = sum(Z) / nn
szz = sum((z - zbar) ** 2 for z in Z)
a = sum((z - zbar) * v for z, v in zip(Z, y)) / szz
b = sum(y) / nn - a * zbar
ga = [(z - zbar) / szz for z in Z]
gb = [1.0 / nn - zbar * (z - zbar) / szz for z in Z]
var_a = sum((g * d) ** 2 for g, d in zip(ga, dy))
var_b = sum((g * d) ** 2 for g, d in zip(gb, dy))
cov = sum(p * q * d * d for p, q, d in zip(ga, gb, dy))
R = a * a
dR = 2 * a * sqrt(var_a)
sK = -b / a
dsK = sqrt(var_b / a ** 2 + b * b * var_a / a ** 4 - 2 * b * cov / a ** 3)
w("y = lambda_K^(-1/2);   dy = 0.5 lambda_K^(-3/2) sigma(lambda_K)")
w("  %-4s %-4s %-12s %-10s %-14s %-12s %s" % ("foil", "Z", "lam_K/pm", "sd/pm", "y /m^-0.5", "dy", "dy/y"))
for e, z, v, d in zip(order, Z, y, dy):
    w("  %-4s %-4.0f %-12.3f %-10.3f %-14.1f %-12.2f %.2e"
      % (e, z, edges[e]["lamK"], edges[e]["sd"], v, d, d / v))
w()
w("Unweighted straight line (the four foils are weighted equally on purpose; their")
w("sd differ fivefold for no physical reason, so weighting would let one foil dominate):")
w("  Zbar = %.2f    Szz = sum (Z - Zbar)^2 = %.1f" % (zbar, szz))
w("  a = sum (Z - Zbar) y / Szz = %.2f m^-0.5" % a)
w("  b = ybar - a Zbar          = %.1f m^-0.5" % b)
w("  da/dy_i = (Z_i - Zbar)/Szz : %s" % "  ".join("%+.6f" % g for g in ga))
w("  db/dy_i = 1/N - Zbar(Z_i - Zbar)/Szz : %s" % "  ".join("%+.6f" % g for g in gb))
w("  var(a) = sum (da/dy_i * dy_i)^2 = %.4f    -> sd(a) = %.3f" % (var_a, sqrt(var_a)))
w("  var(b) = sum (db/dy_i * dy_i)^2 = %.4f    -> sd(b) = %.3f" % (var_b, sqrt(var_b)))
w("  cov(a,b) = %.4f" % cov)
w()
w("  R = a^2 = %.3f^2 = %.6e 1/m" % (a, R))
w("  dR = 2 a sd(a) = 2 x %.3f x %.3f = %.4e 1/m" % (a, sqrt(var_a), dR))
w("  REPORTED: R = (%.4f +- %.4f)e7 1/m   (%+.2f %%, %.1f sigma from CODATA)"
  % (R / 1e7, dR / 1e7, 100 * (R - R_INF) / R_INF, abs(R - R_INF) / dR))
w()
w("  sigma_K = -b/a = %.4f" % sK)
w("  d(sig)/db = -1/a = %.3e      d(sig)/da = b/a^2 = %.3e" % (-1 / a, b / a ** 2))
w("  var(sig) = var(b)/a^2 + b^2 var(a)/a^4 - 2 b cov/a^3 = %.6f" % (dsK ** 2))
w("  REPORTED: sigma_K = %.2f +- %.2f" % (sK, dsK))

OUT.write_text("\n".join(buf), encoding="utf-8")
print("\nwrote %s" % OUT.relative_to(ROOT))
