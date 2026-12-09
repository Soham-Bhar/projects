import re, os, numpy as np, openpyxl, pypdf
from scipy import stats
os.chdir(r"D:\zeeman_effect")
s = open("Zeeman_Lab_Report.typ", encoding="utf-8").read()
body = "\n".join(l for l in s.split("\n") if not l.lstrip().startswith("//"))
print("pages:", len(pypdf.PdfReader("Zeeman_Lab_Report.pdf").pages))
print("em-dash:", body.count("\u2014"), "| U+03BC:", s.count("\u03bc"), "| {,}:", s.count("{,}"),
      "| U+212B:", s.count("\u212b"))
for k in ("fig", "tab", "eq"):
    d = set(re.findall(r"<(" + k + r":[\w-]+)>", s)); r = set(re.findall(r"@(" + k + r":[\w-]+)", s))
    print(f" {k}: {len(d)} def / {len(r)} ref", ("UNDEF " + str(sorted(r - d))) if r - d else "",
          ("UNUSED " + str(sorted(d - r))) if d - r else "")
print(" doubling:", len(re.findall(r"(Figure|Table|Equation)\s+@", s)))
imgs = re.findall(r'"((?:figures|images)/[^"]+)"', s)
print(" images:", imgs, "| missing:", [p for p in imgs if not os.path.isfile(p)] or "none")
for w in ("Interestingly", "Notably", "Strikingly", "worth noting", "decisive", "satisfying", "clearly",
          "obviously", "remarkably", "this proves", "perfect agreement", "the only explanation",
          "PENDING", "laptop", "placeholder", "reserved"):
    if w.lower() in body.lower(): print("  FLAG:", w)
pre = body.split("= References")[0]
print(" citations used:", sorted({m for m in re.findall(r"\[(\d)\]", pre) if m in "1234"}))
for i, l in enumerate(body.split("\n"), 1):
    ls = l.strip()
    if ls.startswith(("#", "$", "]", "[", ")", "//")) or not ls: continue
    if "; " in ls or re.search(r"[a-z]: [a-z]", ls): print(f"  punct L{i}: {ls[:100]}")

ws = openpyxl.load_workbook("data.xlsx").active
c0, lam, n, d = 2.99792458e8, 643.8e-9, 1.4567, 4.04e-3
K = 2 * d * np.sqrt(n * n - 1); P = 4 * np.pi * c0 / K
LIT = 1.75882000838e11; HPL = 6.62607015e-34; QE = 1.602176634e-19
B = np.array([603.0, 504.1, 381.0, 254.6]) * 1e-3; uB = 5e-3; UR = 5 / np.sqrt(5)
two = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3
       for I, c in zip((20, 16, 12, 8), "EFGH")}
ds = np.array([two[I].mean() / 2 for I in (20, 16, 12, 8)])
uds = np.hypot(np.array([two[I].std(ddof=1) for I in (20, 16, 12, 8)]) / np.sqrt(5) / 2, UR / 2)
col = {"n-1": "D", "n": "B", "n+1": "C"}
sv = {k: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3 for k, c in col.items()}
sm = {k: v.mean() for k, v in sv.items()}
us = {k: np.hypot(v.std(ddof=1) / np.sqrt(5), UR) for k, v in sv.items()}
s0, u0 = sm["n"], us["n"]
bad = []


def chk(nm, rep, src, tol=0.012):
    ok = abs(rep - src) <= tol * max(abs(src), 1e-12)
    if not ok: bad.append(nm)
    print(f"  {nm:34s} {rep:11.4f} {src:11.4f}  {'OK' if ok else '** MISMATCH **'}")


print("== numbers ==")
for k, v in (("n-1", 3.6), ("n", 4.8), ("n+1", 2.4)): chk(f"u(s) {k} (um)", v, us[k], 0.03)
chk("2ds 20A (um)", 74.6, two[20].mean()); chk("u(2ds) 20A (um)", 2.7, 2 * uds[0], 0.02)
for i, v in enumerate((1.4, 1.3, 1.4, 2.2)): chk(f"u(ds) pt{i+1} (um)", v, uds[i], 0.06)
em = P * (ds / s0) / B
rel = np.sqrt((uds / ds) ** 2 + (u0 / s0) ** 2 + (uB / B) ** 2 + (0.005 / 4.04) ** 2)
uem = em * rel
for i, v in enumerate((1.68, 1.74, 1.90, 2.07)): chk(f"e/m pt{i+1} e11", v, em[i] / 1e11, 0.004)
for i, v in enumerate((0.08, 0.09, 0.12, 0.24)): chk(f"u(e/m) pt{i+1} e11", v, uem[i] / 1e11, 0.07)
for i, v in enumerate((-1.0, -0.2, 1.2, 1.3)): chk(f"dev pt{i+1} (sigma)", v, (em[i] - LIT) / uem[i], 0.12)
chk("dlam 20A (pm)", 11.1, (ds[0] / s0) * lam ** 2 / K * 1e12, 0.006)
chk("u(dlam) (pm)", 0.5, (ds[0] / s0) * lam ** 2 / K * 1e12 * np.hypot(uds[0] / ds[0], u0 / s0), 0.06)
chk("dnu 20A (GHz)", 8.06, c0 * (ds[0] / s0) / K / 1e9, 0.006)
chk("u(dnu) (GHz)", 0.38, c0 * (ds[0] / s0) / K / 1e9 * np.hypot(uds[0] / ds[0], u0 / s0), 0.03)
k0 = np.sum(B * ds) / np.sum(B * B); e4 = P * k0 / s0
rng = np.random.default_rng(3); N = 300000
ss = rng.normal(s0, u0, N)[:, None]; bb = B[None, :] + rng.normal(0, uB, N)[:, None]
dd = ds[None, :] + rng.normal(0, 1, (N, 4)) * uds[None, :]
u4 = (P * np.sum(bb * dd / ss, 1) / np.sum(bb * bb, 1)).std()
chk("e/m fit e11", 1.77, e4 / 1e11, 0.004); chk("u(e/m) fit e11", 0.07, u4 / 1e11, 0.03)
chk("fit dev (sigma)", 0.1, abs(e4 - LIT) / u4, 0.5)
chk("chi2 origin", 5.6, np.sum(((ds - k0 * B) / uds) ** 2), 0.01)
chk("p(chi2)", 0.13, stats.chi2.sf(np.sum(((ds - k0 * B) / uds) ** 2), 3), 0.1)
w = 1 / uds ** 2; Sw, Sx, Sy, Sxx, Sxy = w.sum(), (w * B).sum(), (w * ds).sum(), (w * B * B).sum(), (w * B * ds).sum()
D = Sw * Sxx - Sx ** 2; m = (Sw * Sxy - Sx * Sy) / D; c = (Sxx * Sy - Sx * Sxy) / D
uc = np.sqrt(Sxx / D); rho = -Sx / np.sqrt(Sw * Sxx)
chk("offset (um)", 7.1, c, 0.01); chk("u(offset) (um)", 3.1, uc, 0.02); chk("offset sigma", 2.3, c / uc, 0.02)
chi1 = np.sum(((ds - (m * B + c)) / uds) ** 2)
chk("chi2 free", 0.1, chi1, 0.5)
chk("p(delta chi2)", 0.02, stats.chi2.sf(np.sum(((ds - k0 * B) / uds) ** 2) - chi1, 1), 0.15)
chk("corr", 0.97, abs(rho), 0.01); chk("free slope e/m e11", 1.36, P * m / s0 / 1e11, 0.01)
chk("offset in 2ds (um)", 14, 2 * c, 0.03)
sh = [100 * (x / rel[0]) ** 2 / 1 for x in (uds[0] / ds[0], u0 / s0, uB / B[0], 0.005 / 4.04)]
tot = np.sum(np.array((uds[0] / ds[0], u0 / s0, uB / B[0], 0.005 / 4.04)) ** 2)
chk("share ds (%)", 59, 100 * (uds[0] / ds[0]) ** 2 / tot, 0.02)
chk("share s (%)", 38, 100 * (u0 / s0) ** 2 / tot, 0.03)
chk("share B (%)", 3.0, 100 * (uB / B[0]) ** 2 / tot, 0.03)
chk("share ds+s (%)", 97, 100 * ((uds[0] / ds[0]) ** 2 + (u0 / s0) ** 2) / tot, 0.01)
chk("rel total 20A (%)", 4.8, 100 * rel[0], 0.01); chk("rel total fit (%)", 4.0, 100 * u4 / e4, 0.03)
chk("rel ds (%)", 3.66, 100 * uds[0] / ds[0]); chk("rel s (%)", 2.97, 100 * u0 / s0)
chk("total if 10 mT (%)", 5.0, 100 * np.sqrt(tot - (uB / B[0]) ** 2 + (2 * uB / B[0]) ** 2), 0.01)
chk("mu_B e-24", 9.3, e4 * HPL / (4 * np.pi) * 1e24, 0.01); chk("m e-31", 9.1, QE / e4 * 1e31, 0.01)
chk("u(mu_B) e-24", 0.4, e4 * HPL / (4 * np.pi) * 1e24 * u4 / e4, 0.07)
print("  fringe table:")
for nm, v1, d1, v4, d4 in (("n-1", 1.59, -2.5, 1.67, -1.6), ("n", 1.68, -1.0, 1.77, 0.1), ("n+1", 1.87, 1.4, 1.96, 3.4)):
    sx, ux = sm[nm], us[nm]
    e1 = P * (ds[0] / sx) / B[0]
    r1 = np.sqrt((uds[0] / ds[0]) ** 2 + (ux / sx) ** 2 + (uB / B[0]) ** 2 + (0.005 / 4.04) ** 2)
    ek = P * np.sum(B * ds) / np.sum(B * B) / sx
    ss = rng.normal(sx, ux, N)[:, None]
    uk = (P * np.sum(bb * dd / ss, 1) / np.sum(bb * bb, 1)).std()
    chk(f"e/m 20A fringe {nm}", v1, e1 / 1e11, 0.006); chk(f"dev 20A {nm}", d1, (e1 - LIT) / (e1 * r1), 0.1)
    chk(f"e/m fit fringe {nm}", v4, ek / 1e11, 0.006); chk(f"dev fit {nm}", d4, (ek - LIT) / uk, 0.15)
chk("n vs n-1 separation (sigma)", 1.1, abs(P * k0 / sm["n"] - P * k0 / sm["n-1"]) / np.hypot(
    (P * np.sum(bb * dd / rng.normal(sm["n"], us["n"], N)[:, None], 1) / np.sum(bb * bb, 1)).std(),
    (P * np.sum(bb * dd / rng.normal(sm["n-1"], us["n-1"], N)[:, None], 1) / np.sum(bb * bb, 1)).std()), 0.12)
chk("set-1 calibration 20A e/m", 1.89, P * (ds[0] / s0) / 0.5345 / 1e11, 0.006)
print("MISMATCHES:", bad or "none")
