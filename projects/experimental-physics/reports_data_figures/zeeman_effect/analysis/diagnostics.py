import numpy as np, openpyxl
ws = openpyxl.load_workbook(r"D:\zeeman_effect\data.xlsx").active

c0, lam, nLG, dLG = 2.99792458e8, 643.8e-9, 1.4567, 4.04e-3
K = 2 * dLG * np.sqrt(nLG**2 - 1)
pref = 4 * np.pi * c0 / K
LIT = 1.75882000838e11
MU_B, HPL = 9.2740100657e-24, 6.62607015e-34

B = np.array([603.0, 504.1, 381.0, 254.6]) * 1e-3
twods = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float)
         for I, c in zip((20, 16, 12, 8), "EFGH")}
ds = np.array([twods[I].mean() / 2 for I in (20, 16, 12, 8)])
dse = np.array([twods[I].std(ddof=1) / np.sqrt(5) / 2 for I in (20, 16, 12, 8)])
s_pool = np.concatenate([[ws[f"{c}{r}"].value for r in range(52, 57)] for c in "DBC"]).astype(float)
s = s_pool.mean()

print("K = 2d sqrt(n^2-1) = %.6e m" % K)
print("free spectral range  lam^2/K = %.4f pm   <->  s = %.2f um" % (lam**2 / K * 1e12, s * 1e6))
R_LG = 5e5
print("quoted resolving power %.0e -> dlam_min = %.4f pm -> %.3f um on the micrometer scale"
      % (R_LG, lam / R_LG * 1e12, (lam / R_LG) / (lam**2 / K) * s * 1e6))
print("2ds/s at 20 A = %.4f  (sigma components merge with next order at 2ds/s = 1)" % (2 * ds[0] / s))
print("splitting in resolution widths: ", np.round(ds / (lam / R_LG / (lam**2 / K) * s), 2))

# free-intercept weighted/unweighted fit of ds vs B
A = np.vstack([B, np.ones_like(B)]).T
p, cov = np.polyfit(B, ds, 1, cov=True)
m, c = p
sm, sc = np.sqrt(np.diag(cov))
rho = cov[0, 1] / (sm * sc)
res = ds - (m * B + c)
ss_tot = ((ds - ds.mean()) ** 2).sum()
print("\nfree-intercept fit of ds on B:")
print("  slope %.3f +- %.3f um/T   intercept %+.3f +- %.3f um   corr(slope,int) = %+.3f"
      % (m * 1e6, sm * 1e6, c * 1e6, sc * 1e6, rho))
print("  R^2 = %.5f   residuals (um) %s" % (1 - (res ** 2).sum() / ss_tot, np.round(res * 1e6, 3)))
print("  intercept / its sd = %.2f sigma from zero" % (c / sc))
print("  -> e/m from slope = %.4e (%+.2f%%)" % (pref * m / s, 100 * (pref * m / s - LIT) / LIT))

k0 = np.sum(B * ds) / np.sum(B * B)
res0 = ds - k0 * B
print("\nthrough-origin fit: %.3f um/T   R^2(about origin model) residuals (um) %s  rms %.2f"
      % (k0 * 1e6, np.round(res0 * 1e6, 3), res0.std(ddof=1) * 1e6))
print("  -> e/m = %.4e (%+.2f%%)" % (pref * k0 / s, 100 * (pref * k0 / s - LIT) / LIT))
print("  ds/B pointwise (um/T):", np.round(ds / B * 1e6, 2))

print("\npointwise e/m with pooled s:")
em = pref * (ds / s) / B
for bb, dd, ee in zip(B, ds, em):
    print("   B=%.1f mT  ds=%.2f um  e/m=%.4e (%+.2f%%)  dnu=%.3f GHz  mu_B B/h=%.3f GHz"
          % (bb * 1e3, dd * 1e6, ee, 100 * (ee - LIT) / LIT, c0 * (dd / s) / K / 1e9, MU_B * bb / HPL / 1e9))

print("\nif a constant %+.2f um offset is subtracted from every ds:" % (c * 1e6))
emc = pref * ((ds - c) / s) / B
print("  ", np.array2string(emc, precision=4), " disc %", np.round(100 * (emc - LIT) / LIT, 2))

# uncertainty-free headline numbers
print("\nHEADLINE 20 A, pooled s: e/m = %.4e C/kg  (%+.2f%%)" % (em[0], 100 * (em[0] - LIT) / LIT))
print("  dlam = %.3f pm, dnu = %.3f GHz, ds/s = %.4f" % ((ds[0] / s) * lam ** 2 / K * 1e12, c0 * (ds[0] / s) / K / 1e9, ds[0] / s))
print("  implied m = %.4e kg using e = 1.602176634e-19" % (1.602176634e-19 / em[0]))
print("  implied mu_B = e hbar /2m = %.4e J/T" % (em[0] * HPL / (4 * np.pi)))
print("  literature mu_B = %.4e J/T -> disc %+.2f%%" % (MU_B, 100 * (em[0] * HPL / (4 * np.pi) - MU_B) / MU_B))
print("\nfit over 4 fields, pooled s: e/m = %.4e (%+.2f%%)" % (pref * k0 / s, 100 * (pref * k0 / s - LIT) / LIT))
print("spread over choice of s at 20 A:")
for nm, cc in (("n-1 to n", "D"), ("n to n+1", "B"), ("n+1 to n+2", "C")):
    sv = np.array([ws[f"{cc}{r}"].value for r in range(52, 57)], float).mean()
    e = pref * (ds[0] / sv) / B[0]
    print("   %-11s %.2f um -> %.4e (%+.2f%%)" % (nm, sv * 1e6, e, 100 * (e - LIT) / LIT))
