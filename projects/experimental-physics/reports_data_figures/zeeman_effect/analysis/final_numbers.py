import numpy as np, openpyxl
from fit_error import fit_budget, shares
ws = openpyxl.load_workbook(r"D:\zeeman_effect\data.xlsx").active

c0, lam, nLG, dLG = 2.99792458e8, 643.8e-9, 1.4567, 4.04e-3
K = 2 * dLG * np.sqrt(nLG ** 2 - 1)
P = 4 * np.pi * c0 / K
LIT, MU_B, HPL, QE = 1.75882000838e11, 9.2740100657e-24, 6.62607015e-34, 1.602176634e-19
M_E = 9.1093837139e-31

CUR = (20, 16, 12, 8)
B = np.array([603.0, 504.1, 381.0, 254.6]) * 1e-3
uB = 5e-3
U_READ = 5.0 / np.sqrt(5)   # um, 0.005 mm per reading, averaged over 5 readings

two = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3
       for I, c in zip(CUR, "EFGH")}
ds = np.array([two[I].mean() / 2 for I in CUR])
sem_ds = np.array([two[I].std(ddof=1) / np.sqrt(5) / 2 for I in CUR])
u_ds = np.sqrt(sem_ds ** 2 + (U_READ / 2) ** 2)

sv = np.array([ws[f"B{r}"].value for r in range(52, 57)], float) * 1e3   # n -> n+1
s, sem_s = sv.mean(), sv.std(ddof=1) / np.sqrt(5)
u_s = np.hypot(sem_s, U_READ)
print(f"adopted s (fringe n) = {s:.2f} +- {u_s:.2f} um  ({100*u_s/s:.2f}%)   SD {sv.std(ddof=1):.2f}, SEM {sem_s:.2f}")

R = ds / s
print("\nper-field quantities with the adopted s")
print(f"{'I':>3} {'B(mT)':>7} {'ds(um)':>8} {'ds/s':>8} {'dlam(pm)':>9} {'dnu(GHz)':>9} "
      f"{'muB*B/h':>8} {'e/m e11':>14} {'dev':>8}")
for i, I in enumerate(CUR):
    e = P * R[i] / B[i]
    rel = np.sqrt((u_ds[i] / ds[i]) ** 2 + (u_s / s) ** 2 + (uB / B[i]) ** 2
                  + (0.005 / 4.04) ** 2)
    print(f"{I:3d} {B[i]*1e3:7.1f} {ds[i]:8.2f} {R[i]:8.4f} {R[i]*lam**2/K*1e12:9.3f} "
          f"{c0*R[i]/K/1e9:9.3f} {MU_B*B[i]/HPL/1e9:8.3f} "
          f"{e/1e11:6.3f}+-{e*rel/1e11:5.3f} {100*(e-LIT)/LIT:+7.2f}%")

# ── through-origin fit; shared terms split from the independent one ─────────
k0 = np.sum(B * R) / np.sum(B * B)
kk, rel4, terms4 = fit_budget(B, ds, u_ds, s, u_s, uB)
e4, u4 = P * k0, P * k0 * rel4
print("\nfit budget (relative, %):  "
      + "  ".join(f"{n} {100*terms4[n]:.3f}" for n in ("ds", "B", "s", "d", "n")))
print("  variance shares (%):     "
      + "  ".join(f"{n} {100*v:.2f}" for n, v in shares(terms4).items()))
print(f"\nthrough-origin fit: slope {k0:.5f} /T -> e/m = ({e4/1e11:.3f} +- {u4/1e11:.3f}) x 10^11 "
      f"({100*u4/e4:.1f}%), {100*(e4-LIT)/LIT:+.2f}% from CODATA, {abs(e4-LIT)/u4:.2f} sigma")
print(f"  residuals of ds/s about the fit (um in ds): "
      f"{np.round((R - k0*B)*s, 2)}")

e1 = P * R[0] / B[0]
rel1 = np.sqrt((u_ds[0]/ds[0])**2 + (u_s/s)**2 + (uB/B[0])**2 + (0.005/4.04)**2)
print(f"20 A single field : e/m = ({e1/1e11:.3f} +- {e1*rel1/1e11:.3f}) x 10^11 ({100*rel1:.1f}%), "
      f"{100*(e1-LIT)/LIT:+.2f}%, {abs(e1-LIT)/(e1*rel1):.2f} sigma")
print(f"  the two estimators differ by {abs(e4-e1)/np.hypot(u4, e1*rel1):.2f} combined sigma")

# ── free-intercept fit, weighted by the repeat SEMs ──────────────────────────
w = 1 / sem_ds ** 2
Sw, Sx, Sy = w.sum(), (w*B).sum(), (w*ds).sum()
Sxx, Sxy = (w*B*B).sum(), (w*B*ds).sum()
D = Sw*Sxx - Sx*Sx
m_ = (Sw*Sxy - Sx*Sy)/D
c_ = (Sxx*Sy - Sx*Sxy)/D
um_, uc_ = np.sqrt(Sw/D), np.sqrt(Sxx/D)
rho = -Sx/np.sqrt(Sw*Sxx)
print(f"\nweighted free-intercept fit (repeat SEMs only):")
print(f"  slope {m_:.1f} +- {um_:.1f} um/T   intercept {c_:+.2f} +- {uc_:.2f} um   corr {rho:+.3f}")
print(f"  intercept is {c_/uc_:.1f} sigma from zero on the repeat scatter alone")
uc_full = np.hypot(uc_, U_READ/2)
print(f"  including the common 0.005 mm reading term: intercept {c_:+.2f} +- {uc_full:.2f} um "
      f"= {c_/uc_full:.1f} sigma")
print(f"  offset in the 2ds reading: {2*c_:.2f} um = {2*c_/U_READ:.2f} x the 5 um reading uncertainty")
print(f"  e/m from that slope: {P*m_*1e-6/(s*1e-6)*1e0:.4e}".replace("e+", "e"))
print(f"  e/m from that slope = {P*m_/s/1e11:.3f} x 10^11 ({100*(P*m_/s-LIT)/LIT:+.1f}%)")

# chi2 of the through-origin model against the full u_ds
chi2_0 = (((ds - k0*B*s/s*s/s*1) - 0)**0)  # placeholder removed below
res0 = ds - (k0 * s) * B / s * 1.0
res0 = ds - np.sum(B*ds)/np.sum(B*B) * B
chi2_origin = np.sum((res0/u_ds)**2)
res1 = ds - (m_*B + c_)
chi2_free = np.sum((res1/u_ds)**2)
print(f"\n  chi2 (through origin, 3 dof) with full u(ds) = {chi2_origin:.2f}")
print(f"  chi2 (free intercept, 2 dof) with full u(ds) = {chi2_free:.2f}")

# ── derived constants ────────────────────────────────────────────────────────
for nm, e, ue in (("four-field fit", e4, u4), ("20 A", e1, e1*rel1)):
    mu = e*HPL/(4*np.pi); umu = mu*ue/e
    mm = QE/e; umm = mm*ue/e
    print(f"\n{nm}: e/m = ({e/1e11:.3f} +- {ue/1e11:.3f})e11 C/kg")
    print(f"   mu_B = ({mu*1e24:.2f} +- {umu*1e24:.2f})e-24 J/T   lit {MU_B*1e24:.4f}  "
          f"({100*abs(mu-MU_B)/MU_B:.1f}%)")
    print(f"   m    = ({mm*1e31:.2f} +- {umm*1e31:.2f})e-31 kg    lit {M_E*1e31:.4f}  "
          f"({100*abs(mm-M_E)/M_E:.1f}%)")
    print(f"   dlam at 603 mT lit = {MU_B*B[0]/HPL*lam**2/c0*1e12:.2f} pm")

print(f"\nchecks: 2ds/s at 20 A = {2*ds[0]/s:.4f};  "
      f"FSR {lam**2/K*1e12:.2f} pm;  P = {P/1e11:.4f}e11")
print(f"s needed for exact CODATA agreement: 20 A {P*ds[0]/(LIT*B[0]):.2f} um, "
      f"fit {P*np.sum(B*ds)/np.sum(B*B)/LIT:.2f} um")
