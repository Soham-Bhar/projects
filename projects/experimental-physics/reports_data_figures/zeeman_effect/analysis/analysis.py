import numpy as np, openpyxl, json, os

ws = openpyxl.load_workbook(r"D:\zeeman_effect\data.xlsx").active

def pairs(ci, cb, r0, r1):
    a = [(ws[f"{ci}{r}"].value, ws[f"{cb}{r}"].value) for r in range(r0, r1 + 1)
         if isinstance(ws[f"{cb}{r}"].value, (int, float))]
    a = np.array(a, float)
    return a[:, 0], np.abs(a[:, 1])

I1u, B1u = pairs("A", "B", 7, 22)
I1d, B1d = pairs("E", "F", 7, 22)
I2u, B2u = pairs("A", "B", 28, 43)
I2d, B2d = pairs("F", "G", 28, 43)

def interp(I, Iv, Bv):
    o = np.argsort(Iv)
    return np.interp(I, Iv[o], Bv[o])

CUR = (20, 16, 12, 8)
print("-- B from the set-2 calibration, local linear interpolation --")
Bm, Bspread = {}, {}
for I in CUR:
    bu, bd = interp(I, I2u, B2u), interp(I, I2d, B2d)
    Bm[I] = 0.5 * (bu + bd) * 1e-3
    Bspread[I] = abs(bu - bd) * 1e-3
    print(f"I={I:2d} A: up {bu:6.1f}  down {bd:6.1f}  mean {Bm[I]*1e3:6.1f} mT  "
          f"(sweep difference {abs(bu-bd):4.1f} mT)")

s_cols = {"n-1 to n": "D", "n to n+1": "B", "n+1 to n+2": "C"}
s_data = {k: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float)
          for k, c in s_cols.items()}
s_pool = np.concatenate([s_data[k] for k in s_cols])
twods = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float)
         for I, c in zip(CUR, "EFGH")}

c0, lam, nLG, dLG = 2.99792458e8, 643.8e-9, 1.4567, 4.04e-3
K = 2 * dLG * np.sqrt(nLG**2 - 1)
pref = 4 * np.pi * c0 / K
LIT = 1.75882000838e11

def report(label, s):
    Bv = np.array([Bm[I] for I in CUR])
    Rv = np.array([twods[I].mean() / 2 / s for I in CUR])
    slope = np.sum(Bv * Rv) / np.sum(Bv * Bv)
    em = pref * slope
    pw = pref * Rv / Bv
    mf, cf = np.polyfit(Bv, Rv, 1)
    print(f"\n[{label}]  s = {s*1e3:.4f} um")
    for I, b, r, e in zip(CUR, Bv, Rv, pw):
        print(f"   I={I:2d} A  B={b*1e3:6.1f} mT  ds={1e3*twods[I].mean()/2:7.2f} um  ds/s={r:.4f}  "
              f"dlam={1e12*r*lam**2/K:6.3f} pm  dnu={1e-9*c0*r/K:6.3f} GHz  e/m={e:.4e} ({100*(e-LIT)/LIT:+6.2f}%)")
    print(f"   through-origin slope {slope:.5f} /T -> e/m = {em:.5e} ({100*(em-LIT)/LIT:+.2f}%)")
    print(f"   free-intercept: slope {mf:.5f} /T, intercept {cf:+.5f} -> e/m = {pref*mf:.4e} ({100*(pref*mf-LIT)/LIT:+.2f}%)")
    print(f"   pointwise mean {pw.mean():.4e} sd {pw.std(ddof=1):.3e};  20 A alone {pw[0]:.4e} ({100*(pw[0]-LIT)/LIT:+.2f}%)")
    return slope, em, pw, Rv, (mf, cf)

for k in s_cols:
    report(k, s_data[k].mean())
slope_p, em_p, pw_p, Rv_p, fi_p = report("pooled 15 readings", s_pool.mean())

# first-setup calibration, for contrast
print("\n-- if the FIRST calibration had been used (20 A) --")
for k in list(s_cols) + ["pooled"]:
    s = s_pool.mean() if k == "pooled" else s_data[k].mean()
    b = 0.5 * (interp(20, I1u, B1u) + interp(20, I1d, B1d)) * 1e-3
    e = pref * (twods[20].mean() / 2 / s) / b
    print(f"   s={k:12s} B={b*1e3:.1f} mT -> e/m {e:.4e} ({100*(e-LIT)/LIT:+.2f}%)")

# ds linearity in B (manual step 8)
Bv = np.array([Bm[I] for I in CUR])
dsv = np.array([twods[I].mean() / 2 for I in CUR])
dse = np.array([twods[I].std(ddof=1) / np.sqrt(5) / 2 for I in CUR])
k0 = np.sum(Bv * dsv) / np.sum(Bv * Bv)
print("\n-- ds against B --")
print("through-origin slope %.5f mm/T; residuals (um): %s" % (k0 * 1e3, np.round((dsv - k0 * Bv) * 1e6, 3)))
mf, cf = np.polyfit(Bv, dsv, 1)
print("free intercept: %.5f mm/T, intercept %+.4f um" % (mf * 1e3, cf * 1e6))
print("sem of ds (um):", np.round(dse * 1e6, 2))
print("relative sem of ds:", np.round(dse / dsv, 4))

print("\n-- s statistics --")
for k in s_cols:
    v = s_data[k]
    print(f"  {k:11s} mean {v.mean()*1e3:7.2f} um  sd {v.std(ddof=1)*1e3:5.2f}  sem {v.std(ddof=1)/np.sqrt(5)*1e3:5.2f}")
print(f"  pooled      mean {s_pool.mean()*1e3:7.2f} um  sd {s_pool.std(ddof=1)*1e3:5.2f}  "
      f"spread(max-min of the three means) {1e3*(s_data['n-1 to n'].mean()-s_data['n+1 to n+2'].mean()):.2f} um "
      f"= {100*(s_data['n-1 to n'].mean()-s_data['n+1 to n+2'].mean())/s_pool.mean():.1f}%")

print("\n-- calibration fits --")
for nm, I, B in (("set1 up", I1u, B1u), ("set1 down", I1d, B1d), ("set2 up", I2u, B2u), ("set2 down", I2d, B2d)):
    m, c = np.polyfit(I, B, 1)
    print(f"  {nm:10s} slope {m:6.3f} mT/A  intercept {c:+6.2f} mT  rms resid {(B-(m*I+c)).std(ddof=2):5.2f} mT")
Ic = np.concatenate([I2u, I2d]); Bc = np.concatenate([B2u, B2d])
m, c = np.polyfit(Ic, Bc, 1)
print(f"  set2 all   slope {m:6.3f} mT/A  intercept {c:+6.2f} mT  rms {(Bc-(m*Ic+c)).std(ddof=2):5.2f} mT")
I1c = np.concatenate([I1u, I1d]); B1c = np.concatenate([B1u, B1d])
m1, c1 = np.polyfit(I1c, B1c, 1)
print(f"  set1 all   slope {m1:6.3f} mT/A  intercept {c1:+6.2f} mT  rms {(B1c-(m1*I1c+c1)).std(ddof=2):5.2f} mT")
print("  incremental dB/dI set2: low (5.1-10 A) %.2f, high (15.2-20 A) %.2f mT/A"
      % ((315-161)/(10-5.1), (603-477)/(20-15.2)))
print("  set2 B/I: %.2f at 5.1 A -> %.2f at 20 A (%.1f%% droop)"
      % (161/5.1, 603/20, 100*(1-(603/20)/(161/5.1))))
print("  set1 B/I: %.2f at 4.8 A -> %.2f at 20 A (%.1f%% droop)"
      % (132.8/4.8, 533/20, 100*(1-(533/20)/(132.8/4.8))))
print("  field ratio set2/set1 at 20 A: %.3f" % (603/533))

json.dump(dict(pref=pref, K=K, LIT=LIT, Bm={str(k): v for k, v in Bm.items()},
               slope_p=slope_p, em_p=em_p, pw_p=list(pw_p), Rv_p=list(Rv_p),
               s_pool=[s_pool.mean(), s_pool.std(ddof=1)],
               s_means={k: [v.mean(), v.std(ddof=1)] for k, v in s_data.items()},
               twods={str(I): [twods[I].mean(), twods[I].std(ddof=1)] for I in CUR},
               fi_p=list(fi_p)),
          open(os.path.join(os.path.dirname(__file__), "res2.json"), "w"), indent=1)
print("\nwrote res2.json")
