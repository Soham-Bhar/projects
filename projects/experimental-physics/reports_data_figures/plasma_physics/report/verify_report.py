"""Pre-submission checks from LAB_REPORT_GUIDE.md 13.1, 13.2, 13.3 and 13.4.

13.2 is done by asserting that each literal string quoted in REPORT.typ is present
AND that the number inside it agrees with the pipeline output it came from
(report_numbers.json for the central values, error_numbers.json for the errors).
"""

import re, os, io, json

S = io.open("REPORT.typ", encoding="utf-8").read()
SN = re.sub(r"\s+", " ", S)   # whitespace-normalised, so re-wrapping cannot break a check
N = json.load(open("report_numbers.json"))
EN = json.load(open("error_numbers.json"))
GO = json.load(open("gauge_offset.json"))
R, ER = N["runs"], EN["runs"]
bad = []

print("=" * 72); print("13.1  CROSS-REFERENCE INTEGRITY"); print("=" * 72)
for k in ("fig", "tab", "eq", "sec"):
    d = set(re.findall(r"<(" + k + r":[A-Za-z0-9_-]+)>", S))
    r = set(re.findall(r"@(" + k + r":[A-Za-z0-9_-]+)", S))
    print("  %-4s: %d defined / %d referenced" % (k, len(d), len(r)))
    if r - d:
        print("    !! REFERENCED BUT UNDEFINED:", sorted(r - d)); bad.append("undef " + k)
    if d - r:
        print("    !! DEFINED BUT NEVER REFERENCED:", sorted(d - r)); bad.append("orphan " + k)
miss = [p for p in re.findall(r'image\("([^"]+)"', S) if not os.path.isfile(p)]
print("  missing images:", miss or "none")
if miss:
    bad.append("images")

print(); print("=" * 72); print("13.3  STYLE AND UNIT AUDIT"); print("=" * 72)
body = [l for l in S.split("\n") if not l.lstrip().startswith("//")]
em = sum(l.count("—") for l in body)
print("  em-dashes in body (must be 0):", em)
if em:
    bad.append("em-dash")
print("  Greek mu U+03BC (should be 0):", S.count("μ"))
print("  '{,}' bugs:", S.count("{,}"))
dbl = re.findall(r"(?:Figure|Table)\s+@(?:fig|tab):", S)
print("  'Figure @fig' doubling:", len(dbl))
if dbl:
    bad.append("doubled")
filler = ["Interestingly", "Notably", "Strikingly", "worth noting", "Remarkably", "clearly",
          "obviously", "of course", "decisive", "satisfying", "this proves",
          "the only explanation", "perfect agreement"]
hits = [w for w in filler if w.lower() in S.lower()]
print("  filler words:", hits or "none")
if hits:
    bad.append("filler")
prose = [t.strip() for t in body
         if t.strip() and not t.strip().startswith(("#", "=", "$", "[", ")", "]"))
         and "](" not in t]
print("  '; ' in prose lines:", sum(t.count("; ") for t in prose))

print(); print("=" * 72)
print("13.2  LITERAL STRINGS IN THE REPORT vs THE PIPELINE OUTPUT")
print("=" * 72)


def chk(literal, value, tol=6e-3, label=None, idx=0):
    """literal must appear in the .typ; number `idx` in it must match `value`."""
    label = label or literal
    present = re.sub(r"\s+", " ", literal) in SN
    nums = re.findall(r"-?\d+\.?\d*", literal)
    num = float(nums[idx]) if len(nums) > idx else None
    okn = value is None or (num is not None and
                            abs(num - value) <= tol * max(abs(value), 1e-12))
    ok = present and okn
    print("  %-46s %-14s %s" % (label[:46], ("%.6g" % value) if value is not None else "-",
                                "OK" if ok else ("** MISSING **" if not present else "** MISMATCH **")))
    if not ok:
        bad.append(label)


# --- minima table (central values) and their uncertainties
for p, pd_s, B_s in [("5", "$22 plus.minus 2$", "$200 plus.minus 20$"),
                     ("6", "$18.6 plus.minus 1.6$", "$230 plus.minus 20$"),
                     ("8", "$10.4 plus.minus 0.7$", "$410 plus.minus 30$")]:
    r, e = R[p + ".0"], ER[p + ".0"]
    chk(pd_s, r["pd_min_hPamm"], 3e-2, "p=%s (pd)min" % p)
    chk(B_s, r["B_from_min"], 3e-2, "p=%s B" % p)
    # the quoted uncertainty, second number in the literal
    for s_, exp, lab in ((pd_s, e["d_pd_min"], "d(pd)min"), (B_s, e["d_B_min"], "dB")):
        q = float(re.findall(r"-?\d+\.?\d*", s_)[1])
        okq = abs(q - exp) <= 0.2 * exp
        print("  %-46s %-14.6g %s" % ("p=%s %s quoted %g" % (p, lab, q), exp,
                                      "OK" if okq else "** MISMATCH **"))
        if not okq:
            bad.append("p=%s %s" % (p, lab))

# --- gamma table, depth route
for p, lit in [("5", "$1.23^(+0.09)_(-0) times 10^(-3)$"),
               ("6", "$1.39^(+0.10)_(-0) times 10^(-3)$"),
               ("8", "$1.67^(+0.13)_(-0) times 10^(-3)$")]:
    r, e = R[p + ".0"], ER[p + ".0"]
    ex = -3
    chk(lit, r["gamma7"] * 10 ** -ex, 6e-3, "p=%s gamma7" % p)
    q = float(re.findall(r"-?\d+\.?\d*", lit)[1]) * 10 ** ex
    okq = abs(q - e["d_gamma7"]) <= 0.1 * e["d_gamma7"]
    print("  %-46s %-14.6g %s" % ("p=%s d(gamma7) quoted %.2g" % (p, q), e["d_gamma7"],
                                  "OK" if okq else "** MISMATCH **"))
    if not okq:
        bad.append("p=%s dgamma7" % p)

a, q_, sc_, cc = N["adopted"], N["reference"], N["scaling"], N["constants_check"]
ea, ec = EN["adopted"], EN["collapse"]

chk("$1.43^(+0.11)_(-0) times 10^(-3)$", a["gamma"] * 1e3, 6e-3, "adopted gamma")
chk("At $+7.6%$ it is four", ea["r_gamma_pct"], 1e-2, "gamma relative error")
chk("31% spread across those three pressures", a["spread_frac"] * 100, 2e-2, "spread")
_r = ea["ratio_spread_to_propagated"]
_ok = ("four times smaller than the 31% spread" in SN) and abs(_r - 4) < 0.5
print("  %-46s %-14.6g %s" % ("spread / propagated stated as 'four'", _r,
                              "OK" if _ok else "** MISMATCH **"))
if not _ok:
    bad.append("spread / propagated")
chk('$(p d)_"min" = 22.0 plus.minus 2.3$ hPa$dot$mm at 5 hPa', ec["pd_min_5"], 6e-3, "collapse 5 hPa")
chk("$10.4 plus.minus 0.7$ at 8 hPa", ec["pd_min_8"], 6e-3, "collapse 8 hPa")
chk("$11.6 plus.minus 2.4$", ec["diff"], 6e-3, "collapse difference")
chk("or 4.8 standard deviations", 4.83, 2e-2, "collapse n sigma")
chk("minima being 4.8 standard deviations apart", 4.83, 2e-2, "collapse restated")
# --- section 4.3, the gauge-offset evidence
chk("ultimate pressure of 0.05 hPa, eighty times below",
    GO["pump_ultimate_hPa"], 1e-9, "pump ultimate")
chk("would not fall below 4 hPa", GO["gauge_floor_hPa"], 1e-9, "gauge floor")
chk("range begins at 1 hPa [5]", 1.0, 1e-9, "gauge range floor")
chk("constant is 3.74 hPa, within 7% of that floor", GO["offset"], 3e-3, "fitted offset")
chk("spread, 5 to 8 hPa], [68%], [24%], [0],", GO["spread_raw_pct"], 3e-2, "spread as read", idx=2)
chk("mean / hPa$dot$mm], [17.0], [6.0], [7.6 [2]],", GO["pd_raw_mean"], 3e-2, "pd mean as read", idx=0)
chk("[281], [730], [487 [1]],", GO["B_raw_mean"], 3e-2, "B as read")
chk("spread, 5 to 8 hPa], [68%], [24%], [0],", GO["spread_cor_pct"], 3e-2, "spread corrected", idx=3)
chk("mean / hPa$dot$mm], [17.0], [6.0], [7.6 [2]],", GO["pd_cor_mean"], 3e-2, "pd mean corrected", idx=1)
chk("any $c$ between 3.0 and 4.0 hPa lands within 30%", 30.0, 0.2, "offset scan range", idx=2)
chk("[281], [730], [487 [1]],", GO["B_cor_mean"], 3e-2, "B corrected", idx=1)
chk("prop p^(-1.01)$", GO["expo_cor"], 1e-2, "corrected exponent", idx=0)
_pct = abs(GO["offset"] - GO["gauge_floor_hPa"]) / GO["gauge_floor_hPa"] * 100
_ok = _pct <= 7.0
print("  %-46s %-14.3g %s" % ("offset agrees with floor to within 7%", _pct,
                              "OK" if _ok else "** MISMATCH **"))
if not _ok:
    bad.append("offset vs floor")
chk("shift of 0.45% in $gamma$", 0.449, 2e-2, "A/B shift")
chk("overshoots of 64.1 V", EN["overshoot_needed"]["low"]["overshoot"], 2e-2, "overshoot low")
chk("and 107.2 V against the 5 V quoted", EN["overshoot_needed"]["high"]["overshoot"], 6e-3,
    "overshoot high")
chk("quoted, 13 to 21 times too large",
    EN["overshoot_needed"]["low"]["overshoot"] / EN["dU"], 0.05, "ramp factor low")
chk("$delta p = 50$ Pa", EN["dp"] * 100, 1e-9, "dp")
chk("$delta d = 0.005$ mm", EN["dd"], 1e-9, "dd")
chk("$delta U = 5$ V", EN["dU"], 1e-9, "dU")
chk("at the measured $K = 6.56$ it multiplies", a["K_mean"], 2e-3, "K mean")
chk('$U_"min"$ by 6.6.', a["K_mean"], 2e-2, "amplification")
chk('$434.2^(+0)_(-5)$ V', a["U_min_mean"], 6e-3, "U_min mean")
chk("$+32.8%$, $21 sigma$", q_["U_min_disc_pct"], 6e-3, "U_min excess")

# the "four orders of magnitude" claim must survive dropping the 4 hPa column
import numpy as _np
_vals = []
for _p in ("5.0", "6.0", "8.0"):
    _vals += [R[_p]["gamma7"], R[_p]["gamma9"], R[_p]["lin_gamma"], R[_p]["nl_gamma"]]
_ord = _np.log10(max(_vals) / min(_vals))
_ok = ("spans four orders of magnitude" in SN) and 3.5 <= _ord < 5.5
print("  %-46s %-14.3g %s" % ("gamma table spans 'four orders'", _ord,
                              "OK" if _ok else "** MISMATCH **"))
if not _ok:
    bad.append("orders of magnitude")

print()
print("  4 hPa must appear as data only, never as a derived result:")
_gone = ["(1.43 plus.minus 0.11)", "$22 plus.minus 3$", "$250 plus.minus 30$", "$(2.31 plus.minus 0.17) times 10^(-4)$",
         "[4], [10], [2.90 to 5.60]", "[4], [559.4], [2.108]", "hd[4 hPa]"]
for _g in _gone:
    _ok = _g not in SN
    print("    %-44s %s" % ("removed: " + _g[:42], "OK" if _ok else "** STILL PRESENT **"))
    if not _ok:
        bad.append("4 hPa residue " + _g[:20])
_kept = ["The 4 hPa run is plotted throughout but no quantity is derived from it",
         "The 4 hPa points are plotted but not fitted"]
for _k in _kept:
    _ok = re.sub(r"\s+", " ", _k) in SN
    print("    %-44s %s" % ("kept: " + _k[:42], "OK" if _ok else "** MISSING **"))
    if not _ok:
        bad.append("4 hPa note missing")

print()
print("  structural guards:")
import re as _re
_subs = _re.findall(r"\*\((\w)\) [A-Z]", S)
_ok = _subs == ["a", "b", "c", "d", "e"]
print("    %-44s %s" % ("sub-points (a) to (e) all present: " + "".join(_subs),
                        "OK" if _ok else "** MISSING **"))
if not _ok:
    bad.append("lettered sub-points")
for _q, _key in (("Q1 curve shape", "why a minimum exists"),
                 ("Q2 pressure shift", "why it moves too far"),
                 ("Q3 application", "An application of the Townsend discharge")):
    _p = _key in S
    print("    %-44s %s" % (_q + " answered", "OK" if _p else "** MISSING **"))
    if not _p:
        bad.append(_q)

print(); print("=" * 72); print("13.4  PAGE COUNT"); print("=" * 72)
d = open("REPORT.pdf", "rb").read()
print("  pages:", len(re.findall(rb"/Type\s*/Page\b", d)))

print(); print("=" * 72)
print("ALL CHECKS PASSED" if not bad else "FAILURES (%d): %r" % (len(bad), bad))
print("=" * 72)
