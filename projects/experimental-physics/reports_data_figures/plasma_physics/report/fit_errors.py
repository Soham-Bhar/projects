"""
Diagnostic only. How much do the quoted error bars change if the fit uncertainties
are put back in alongside the three instrumental terms?

The report carries dp, dd, dU only. Table 3 and the linearisation row of Table 5
therefore carry no error bar at all. This script works out what they would be.

Linearisation, y = d/U against x = ln d, ordinary least squares:

    s^2      = sum(residual^2)/(n-2)
    var(m)   = s^2 / Sxx,            Sxx = sum((x - xbar)^2)
    var(c)   = s^2 (1/n + xbar^2/Sxx)
    cov(m,c) = -s^2 xbar / Sxx

    B = 10/(m p)          r_B^2 = r_m^2 + r_p^2
    K = 0.1 A p exp(-c/m)
        var(ln K) = var(p)/p^2 + var(c)/m^2 + c^2 var(m)/m^4 - 2 c cov(m,c)/m^3
    gamma = 1/(e^K - 1)   r_gamma = (1+gamma) K r_K

The covariance term is kept because c and m are strongly correlated whenever
xbar is not zero, and dropping it would badly misstate var(ln K).

Run:  python fit_errors.py
"""

import json
import numpy as np
import openpyxl
from scipy.optimize import curve_fit

A, E = 20.0, np.e
DP, DD, DU = 0.5, 0.005, 5.0
EP_MAX = 1140.0
USE = [5.0, 6.0, 8.0]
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
res = {}

print("=" * 86)
print("LINEARISATION: formal fit errors on the slope and intercept")
print("=" * 86)
print("%5s %4s %11s %9s %11s %9s %8s %8s"
      % ("p", "n", "m", "dm/m %", "c", "dc/c %", "corr", "s"))
lin = {}
for p in USE:
    d, u = DATA[p]
    keep = u / (0.1 * p * d) <= EP_MAX
    x, y = np.log(d[keep]), (d / u)[keep]
    n = len(x)
    xbar = x.mean()
    Sxx = ((x - xbar) ** 2).sum()
    m, c = np.polyfit(x, y, 1)
    resid = y - (m * x + c)
    s2 = (resid ** 2).sum() / (n - 2)
    var_m = s2 / Sxx
    var_c = s2 * (1.0 / n + xbar ** 2 / Sxx)
    cov_mc = -s2 * xbar / Sxx
    corr = cov_mc / np.sqrt(var_m * var_c)
    lin[p] = dict(n=n, m=m, c=c, var_m=var_m, var_c=var_c, cov=cov_mc,
                  corr=corr, s=np.sqrt(s2), xbar=xbar, Sxx=Sxx)
    print("%5.0f %4d %11.6f %9.2f %11.6f %9.2f %8.3f %8.2e"
          % (p, n, m, 100 * np.sqrt(var_m) / m, c, 100 * np.sqrt(var_c) / abs(c),
             corr, np.sqrt(s2)))

print()
print("=" * 86)
print("B and gamma from the linearisation, instrumental only vs with fit errors")
print("=" * 86)
print("%5s | %8s %9s %9s | %10s %10s %10s"
      % ("p", "B", "dB inst", "dB +fit", "gamma", "dg inst", "dg +fit"))
for p in USE:
    q = lin[p]
    m, c = q["m"], q["c"]
    rp = DP / p
    B = 10.0 / (m * p)
    r_m = np.sqrt(q["var_m"]) / abs(m)
    dB_inst = B * rp                       # fit slope taken as exact, as in the report
    dB_fit = B * np.hypot(r_m, rp)
    K = 0.1 * A * p * np.exp(-c / m)
    g = 1.0 / (np.exp(K) - 1.0)
    # instrumental only: K depends on p alone once m and c are fixed
    r_K_inst = rp
    var_lnK_fit = (rp ** 2 + q["var_c"] / m ** 2 + c ** 2 * q["var_m"] / m ** 4
                   - 2 * c * q["cov"] / m ** 3)
    r_K_fit = np.sqrt(max(var_lnK_fit, 0.0))
    dg_inst = g * (1 + g) * K * r_K_inst
    dg_fit = g * (1 + g) * K * r_K_fit
    lin[p].update(B=B, dB_inst=dB_inst, dB_fit=dB_fit, K=K, g=g,
                  dg_inst=dg_inst, dg_fit=dg_fit,
                  rK_inst=r_K_inst, rK_fit=r_K_fit)
    print("%5.0f | %8.1f %9.1f %9.1f | %10.3e %10.1e %10.1e"
          % (p, B, dB_inst, dB_fit, g, dg_inst, dg_fit))

print()
print("relative error on gamma, linearisation route")
print("%5s %14s %14s %12s" % ("p", "instrumental", "with fit", "inflation"))
for p in USE:
    q = lin[p]
    a_, b_ = 100 * q["dg_inst"] / q["g"], 100 * q["dg_fit"] / q["g"]
    print("%5.0f %13.1f%% %13.0f%% %11.0fx" % (p, a_, b_, b_ / a_))

# ---------------------------------------------------------------- NLSQ
print()
print("=" * 86)
print("NON-LINEAR FIT: parameter errors from the covariance matrix")
print("=" * 86)


def paschen(pd, umin, pdmin):
    x = np.maximum(np.asarray(pd, float) / pdmin, 1 / E + 1e-6)
    return umin * x / (1 + np.log(x))


print("%5s | %8s %8s | %9s %9s | %7s | %10s %10s"
      % ("p", "U_min", "dU_min", "(pd)min", "d(pd)min", "corr", "gamma", "d(gamma)"))
nl = {}
for p in USE:
    d, u = DATA[p]
    keep = u / (0.1 * p * d) <= EP_MAX
    pd_si = (0.1 * p * d)[keep]
    po, pc = curve_fit(paschen, pd_si, u[keep], p0=(430, 0.8),
                       bounds=([150, 0.05], [1500, 12]), maxfev=300000)
    um, pm = po
    dum, dpm = np.sqrt(np.diag(pc))
    corr = pc[0, 1] / np.sqrt(pc[0, 0] * pc[1, 1])
    K = A * pm / E
    g = 1.0 / (np.exp(K) - 1.0)
    dg = g * (1 + g) * K * (dpm / pm)
    nl[p] = dict(um=um, dum=dum, pm=pm, dpm=dpm, corr=corr, g=g, dg=dg)
    print("%5.0f | %8.1f %8.1f | %9.3f %9.3f | %7.3f | %10.2e %10.1e"
          % (p, um, dum, pm, dpm, corr, g, dg))

print()
print("=" * 86)
print("SUMMARY: relative error on gamma by route, 5/6/8 hPa")
print("=" * 86)
print("%-34s %14s %14s" % ("route", "instrumental", "with fit"))
dep = 100 * (1 + 1.43e-3) * 6.56 * (DU / 434.22)
print("%-34s %13.1f%% %14s" % ("depth of minimum (no fit)", dep, "same"))
li = [100 * lin[p]["dg_inst"] / lin[p]["g"] for p in USE]
lf = [100 * lin[p]["dg_fit"] / lin[p]["g"] for p in USE]
print("%-34s %13.1f%% %13.0f%%" % ("linearisation", np.mean(li), np.mean(lf)))
nf = [100 * nl[p]["dg"] / nl[p]["g"] for p in USE]
print("%-34s %13s %13.0f%%" % ("non-linear fit", "not quoted", np.mean(nf)))

print()
print("Is the formal fit error mostly noise, or mostly model misfit?")
for p in USE:
    d, u = DATA[p]
    keep = u / (0.1 * p * d) <= EP_MAX
    x, y = np.log(d[keep]), (d / u)[keep]
    m, c = np.polyfit(x, y, 1)
    r_ = y - (m * x + c)
    sign_changes = int(np.sum(np.sign(r_[1:]) != np.sign(r_[:-1])))
    # scatter of the repeats converted into the same units, for comparison
    print("  p=%.0f hPa  s = %.2e mm/V   residual sign changes %d of %d  (random ~ %d)"
          % (p, lin[p]["s"], sign_changes, len(x) - 1, (len(x) - 1) // 2))

json.dump({str(p): {k: float(v) for k, v in lin[p].items()} for p in USE},
          open("fit_errors.json", "w"), indent=2)

# ---- do the enlarged error bars reconcile the routes with each other?
print()
print("=" * 86)
print("Do the enlarged bars reconcile the linearisation with the depth route?")
print("=" * 86)
EN = json.load(open("error_numbers.json"))
print("%5s %12s %12s | %12s %12s | %8s %8s"
      % ("p", "g depth", "dg depth", "g linear", "dg linear", "ratio", "n sigma"))
for p in USE:
    gd = EN["runs"][str(p)]["gamma7"]; dgd = EN["runs"][str(p)]["d_gamma7"]
    gl = lin[p]["g"]; dgl = lin[p]["dg_fit"]
    sig = np.hypot(dgd, dgl)
    print("%5.0f %12.3e %12.1e | %12.3e %12.1e | %8.1f %8.1f"
          % (p, gd, dgd, gl, dgl, gd / gl, abs(gd - gl) / sig))

print()
print("effective independence: the formal errors assume uncorrelated residuals")
for p in USE:
    d, u = DATA[p]
    keep = u / (0.1 * p * d) <= EP_MAX
    x, y = np.log(d[keep]), (d / u)[keep]
    m, c = np.polyfit(x, y, 1)
    r_ = y - (m * x + c)
    n = len(r_)
    rho = np.corrcoef(r_[:-1], r_[1:])[0, 1]          # lag-1 autocorrelation
    n_eff = n * (1 - rho) / (1 + rho) if rho < 1 else 1.0
    print("  p=%.0f hPa  n=%2d  lag-1 autocorrelation %.3f  -> n_eff ~ %.1f, "
          "errors understated by ~%.1fx"
          % (p, n, rho, max(n_eff, 1.0), np.sqrt(n / max(n_eff, 1.0))))

print()
print("same comparison with the autocorrelation inflation applied to the fit error")
for p in USE:
    d, u = DATA[p]
    keep = u / (0.1 * p * d) <= EP_MAX
    x, y = np.log(d[keep]), (d / u)[keep]
    m, c = np.polyfit(x, y, 1)
    r_ = y - (m * x + c)
    n = len(r_)
    rho = np.corrcoef(r_[:-1], r_[1:])[0, 1]
    infl = np.sqrt(n / max(n * (1 - rho) / (1 + rho), 1.0))
    gd = EN["runs"][str(p)]["gamma7"]; dgd = EN["runs"][str(p)]["d_gamma7"]
    gl = lin[p]["g"]; dgl = lin[p]["dg_fit"] * infl
    sig = np.hypot(dgd, dgl)
    print("  p=%.0f hPa  dg linear inflated %.1fx to %.1e  ->  %.1f sigma"
          % (p, infl, dgl, abs(gd - gl) / sig))
