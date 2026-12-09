import numpy as np, openpyxl
from fit_error import fit_budget, shares
ws = openpyxl.load_workbook(r"D:\zeeman_effect\data.xlsx").active

c0, lam, nLG, dLG = 2.99792458e8, 643.8e-9, 1.4567, 4.04e-3
K = 2 * dLG * np.sqrt(nLG ** 2 - 1)
P = 4 * np.pi * c0 / K
LIT = 1.75882000838e11

CUR = (20, 16, 12, 8)
B = np.array([603.0, 504.1, 381.0, 254.6]) * 1e-3     # T
uB = 5e-3                                              # T, common systematic

# micrometer readings, mm -> µm
two = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3
       for I, c in zip(CUR, "EFGH")}
# interval label -> (column, fringe the manual's "lower fringe" rule assigns it to)
INT = {"n-1 -> n": ("D", "n-1"), "n -> n+1": ("B", "n"), "n+1 -> n+2": ("C", "n+1")}
sdat = {k: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3
        for k, (c, _) in INT.items()}
spool = np.concatenate(list(sdat.values()))

U_READ = 5.0 / np.sqrt(5)   # um, 0.005 mm per reading, averaged over 5 readings

ds = np.array([two[I].mean() / 2 for I in CUR])
sem_ds = np.array([two[I].std(ddof=1) / np.sqrt(5) / 2 for I in CUR])
u_ds = np.sqrt(sem_ds ** 2 + (U_READ / 2) ** 2)        # reading is 2ds, so µ/2 on ds

print("=" * 78)
print("PER-POINT INPUTS")
print(f"{'I':>3} {'B (mT)':>8} {'2ds (um)':>9} {'ds (um)':>8} {'SEM':>6} {'u(ds)':>6} {'rel':>7}")
for I, b, d_, se, u in zip(CUR, B, ds, sem_ds, u_ds):
    print(f"{I:3d} {b*1e3:8.1f} {2*d_:9.2f} {d_:8.2f} {se:6.2f} {u:6.2f} {100*u/d_:6.2f}%")

print("\nFRINGE SEPARATIONS")
print(f"{'interval':12s} {'fringe':>7} {'mean':>8} {'SD':>6} {'SEM':>6} {'u(s)':>6} {'rel':>7}")
cand = {}
for k, (col, fr) in INT.items():
    v = sdat[k]
    sem = v.std(ddof=1) / np.sqrt(5)
    u = np.sqrt(sem ** 2 + U_READ ** 2)
    cand[k] = (v.mean(), u, fr)
    print(f"{k:12s} {fr:>7} {v.mean():8.2f} {v.std(ddof=1):6.2f} {sem:6.2f} {u:6.2f} {100*u/v.mean():6.2f}%")
sem_p = spool.std(ddof=1) / np.sqrt(15)
cand["pooled"] = (spool.mean(), np.sqrt(sem_p ** 2 + U_READ ** 2), "mixed")
print(f"{'pooled':12s} {'mixed':>7} {spool.mean():8.2f} {spool.std(ddof=1):6.2f} {sem_p:6.2f} "
      f"{cand['pooled'][1]:6.2f} {100*cand['pooled'][1]/spool.mean():6.2f}%")


def single(s, us, i=0):
    """e/m from one field."""
    em = P * (ds[i] / s) / B[i]
    rel = np.hypot(np.hypot(u_ds[i] / ds[i], us / s), uB / B[i])
    return em, em * rel


def fitfour(s, us):
    """through-origin fit of ds on B; shared terms split from the independent one."""
    k, rel, _ = fit_budget(B, ds, u_ds, s, us, uB)
    return P * k / s, P * k / s * rel


print("\n" + "=" * 78)
print("WHICH FRINGE?  e/m against CODATA 1.75882e11 C/kg")
print(f"{'interval':12s} {'fringe':>7} | {'20 A alone':>22} {'dev':>8} | {'four-field fit':>22} {'dev':>8}")
rows = []
for k in list(INT) + ["pooled"]:
    s, us, fr = cand[k]
    e1, u1 = single(s, us)
    e4, u4 = fitfour(s, us)
    d1 = 100 * (e1 - LIT) / LIT
    d4 = 100 * (e4 - LIT) / LIT
    n1 = (e1 - LIT) / u1
    n4 = (e4 - LIT) / u4
    rows.append((k, fr, e1, u1, d1, n1, e4, u4, d4, n4))
    print(f"{k:12s} {fr:>7} | {e1/1e11:7.3f} +- {u1/1e11:5.3f} ({100*u1/e1:4.1f}%) "
          f"{d1:+7.2f}% {n1:+5.2f}s | {e4/1e11:7.3f} +- {u4/1e11:5.3f} ({100*u4/e4:4.1f}%) "
          f"{d4:+7.2f}% {n4:+5.2f}s")

best1 = min(rows[:3], key=lambda r: abs(r[5]))
best4 = min(rows[:3], key=lambda r: abs(r[9]))
print(f"\nclosest on the 20 A point : {best1[0]}  (fringe {best1[1]}, {best1[5]:+.2f} sigma)")
print(f"closest on the four-field fit: {best4[0]}  (fringe {best4[1]}, {best4[9]:+.2f} sigma)")

# how well can the three be told apart?
print("\nseparation between candidates (four-field fit), in units of the quoted uncertainty:")
for i in range(3):
    for j in range(i + 1, 3):
        a, b2 = rows[i], rows[j]
        print(f"  {a[0]:12s} vs {b2[0]:12s}: {abs(a[6]-b2[6])/np.hypot(a[7],b2[7]):.2f} sigma "
              f"({100*abs(a[6]-b2[6])/b2[6]:.1f}% apart)")

# what s would be needed for exact agreement?
print("\ns required for exact agreement with CODATA:")
print(f"   from the 20 A point  : {P*ds[0]/(LIT*B[0]):.2f} um")
Rk = np.sum(B * ds) / np.sum(B * B)
print(f"   from the four-field fit: {P*Rk/LIT:.2f} um")

print("\n" + "=" * 78)
print("ERROR BUDGET, adopted interval n -> n+1 (fringe n)")
s, us, _ = cand["n -> n+1"]
for lbl, i in (("20 A", 0),):
    terms = [("d s  (0.005 mm reading / 2, with repeat SEM)", u_ds[i] / ds[i]),
             ("s    (0.005 mm reading, with repeat SEM)", us / s),
             ("B    (5 mT probe placement)", uB / B[i]),
             ("d    (4.04 mm, last digit)", 0.005 / 4.04),
             ("n    (1.4567, last digit) via n/(n^2-1)", (nLG / (nLG ** 2 - 1)) * 0.00005)]
    tot = np.sqrt(sum(t[1] ** 2 for t in terms))
    print(f"\n  at {lbl}:")
    for nm, t in terms:
        print(f"    {nm:46s} {100*t:6.3f}%   ({100*t**2/tot**2:5.1f}% of the variance)")
    print(f"    {'TOTAL in quadrature':46s} {100*tot:6.3f}%")
    e = P * (ds[i] / s) / B[i]
    print(f"    e/m = ({e/1e11:.3f} +- {e*tot/1e11:.3f}) x 10^11 C/kg   "
          f"= {100*abs(e-LIT)/LIT:.1f}% from CODATA, {abs(e-LIT)/(e*tot):.2f} sigma")

e4, u4 = fitfour(s, us)
print(f"\n  four-field through-origin fit: e/m = ({e4/1e11:.3f} +- {u4/1e11:.3f}) x 10^11 C/kg "
      f"= {100*abs(e4-LIT)/LIT:.1f}% from CODATA, {abs(e4-LIT)/u4:.2f} sigma")

# offset vs reading uncertainty
m_, c_ = np.polyfit(B, ds, 1)
print(f"\n  fitted zero-field offset in ds: {c_:.2f} um  = {2*c_:.2f} um in the 2ds reading, "
      f"{2*c_/U_READ:.2f} x the quoted 5 um reading uncertainty")

# does the trend survive the new error bars?
print("\n  pointwise e/m with the adopted s, against CODATA:")
for I, b, d_, u in zip(CUR, B, ds, u_ds):
    e, ue = single(s, us, CUR.index(I))
    print(f"    I={I:2d} A: {e/1e11:6.3f} +- {ue/1e11:5.3f}  ({100*(e-LIT)/LIT:+6.2f}%, {(e-LIT)/ue:+5.2f} sigma)")
