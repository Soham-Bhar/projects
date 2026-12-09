"""
Step 1 - convert every .xry instrument file into Excel workbooks.

Writes three workbooks into data_excel/:

  exp1_full_runs.xlsx     the 2.5-26 deg NaCl survey scans (Bragg orders)
  exp1_short_runs.xlsx    one sheet per tube voltage, for the Duane-Hunt analysis
  exp2_transmission.xlsx  references and foils, with transmission T = R_foil / R_ref

Everything that is simple arithmetic is written as a LIVE EXCEL FORMULA, not as a
number, so that the whole chain
    beta -> lambda -> mean of runs -> background -> net rate -> transmission
can be inspected and checked cell by cell.  Curve fitting is done later, in Python.

Cells shaded green hold formulas; cells shaded yellow hold input constants.
"""
import sys
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter

sys.path.insert(0, str(Path(__file__).parent))
from constants import (C_LIGHT, D_NACL, E_CHARGE, HC_OVER_E, K_EDGE_KEV, MO_KA, MO_KB,
                       N_BACKGROUND, R_INF, Z_NUMBER)
from xry_reader import read_xry

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "data_excel"
OUT.mkdir(exist_ok=True)

HDR_FILL = PatternFill("solid", fgColor="D9D9D9")
CONST_FILL = PatternFill("solid", fgColor="FFF2CC")
CALC_FILL = PatternFill("solid", fgColor="E2EFDA")
BOLD = Font(bold=True)
ITALIC = Font(italic=True, size=9, color="555555")
_SIDE = Side(style="thin", color="BFBFBF")
THIN = Border(left=_SIDE, right=_SIDE, top=_SIDE, bottom=_SIDE)

# Number of rows reserved on each voltage sheet for the points fed to the onset fit.
FIT_ROWS = 12


def header(ws, row, labels, widths=None):
    for j, text in enumerate(labels, start=1):
        c = ws.cell(row=row, column=j, value=text)
        c.font = BOLD
        c.fill = HDR_FILL
        c.border = THIN
        c.alignment = Alignment(horizontal="center", wrap_text=True)
    for j, w in enumerate(widths or [], start=1):
        ws.column_dimensions[get_column_letter(j)].width = w


def note(ws, row, text):
    ws.cell(row=row, column=1, value=text).font = ITALIC


def constants_sheet(wb, extra=()):
    """One sheet holding every constant; the other sheets reference its cells."""
    ws = wb.create_sheet("constants", 0)
    for col, width in zip("ABCD", (26, 18, 14, 62)):
        ws.column_dimensions[col].width = width
    header(ws, 1, ["quantity", "value", "unit", "source / meaning"])
    rows = [
        ("d_NaCl", D_NACL, "pm", "NaCl (200) lattice plane spacing (lab manual)"),
        ("hc_over_e", HC_OVER_E, "pm kV", "lambda_min[pm] = hc_over_e / U[kV]; from exact h, c, e"),
        ("h_CODATA", 6.62607015e-34, "J s", "exact by SI definition since 2019"),
        ("e_charge", E_CHARGE, "C", "exact by SI definition"),
        ("c_light", C_LIGHT, "m/s", "exact by SI definition"),
        ("Mo_Kalpha", MO_KA, "pm", "Mo K-alpha emission line of the anode"),
        ("Mo_Kbeta", MO_KB, "pm", "Mo K-beta emission line of the anode"),
        ("R_inf", R_INF, "1/m", "Rydberg constant, CODATA 2022"),
        ("n_background", N_BACKGROUND, "points", "points at the scan start averaged for background"),
    ]
    rows += list(extra)
    for i, (name, val, unit, src) in enumerate(rows, start=2):
        ws.cell(row=i, column=1, value=name).font = BOLD
        c = ws.cell(row=i, column=2, value=val)
        c.fill = CONST_FILL
        c.border = THIN
        ws.cell(row=i, column=3, value=unit)
        ws.cell(row=i, column=4, value=src)
    ws.freeze_panes = "A2"
    return ws, {name: "constants!$B$%d" % i for i, (name, *_) in enumerate(rows, start=2)}


def lam_formula(beta_cell, dref):
    """Bragg's law, first order: lambda = 2 d sin(beta)."""
    return "=2*%s*SIN(RADIANS(%s))" % (dref, beta_cell)


def align_runs(runs):
    """Put several scans on one angular grid.

    Repeat runs were not always recorded over the same angular range (at 22 kV,
    for instance, one scan covers 4.0-7.8 deg and the other 4.5-8.2 deg).  Rows
    must therefore be matched by ANGLE, never by row index, or the two runs end
    up offset against each other.  The grid is the set of angles every run has.
    """
    tables = [{round(b, 2): v for b, v in zip(r["beta"], r["rate"])} for r in runs]
    grid = sorted(set(tables[0]).intersection(*tables[1:]))
    return grid, [[t[b] for b in grid] for t in tables]


# --------------------------------------------------------------------- exp 1, full survey scans
def build_exp1_full():
    runs = [read_xry(f) for f in sorted((ROOT / "exp1" / "full_runs").glob("*.xry"))]
    wb = Workbook()
    wb.remove(wb.active)
    _, C = constants_sheet(wb)

    ws = wb.create_sheet("data")
    labels = (["beta / deg", "lambda / pm"]
              + ["R run%d / s^-1" % (i + 1) for i in range(len(runs))]
              + ["R mean / s^-1"])
    header(ws, 1, labels, [12, 13] + [15] * len(runs) + [15])
    grid, aligned = align_runs(runs)
    n = len(grid)
    c0, c1 = 3, 2 + len(runs)
    for i in range(n):
        r = i + 2
        ws.cell(row=r, column=1, value=grid[i])
        ws.cell(row=r, column=2, value=lam_formula("A%d" % r, C["d_NaCl"])).fill = CALC_FILL
        for j in range(len(runs)):
            ws.cell(row=r, column=c0 + j, value=aligned[j][i])
        ws.cell(row=r, column=c1 + 1,
                value="=AVERAGE(%s%d:%s%d)" % (get_column_letter(c0), r, get_column_letter(c1), r)
                ).fill = CALC_FILL
    ws.freeze_panes = "A2"
    note(ws, n + 3, "U = %.0f kV, I = %.2f mA, dt = %.0f s/step, d(beta) = %.2f deg."
         % (runs[0]["U"], runs[0]["I"], runs[0]["dt"], runs[0]["dbeta"]))

    ws2 = wb.create_sheet("bragg_peaks")
    header(ws2, 1, ["line", "order n", "lambda_lit / pm", "beta_measured / deg",
                    "beta_theory / deg", "d_measured / pm", "deviation in d / %"],
           [10, 9, 16, 19, 17, 17, 18])
    plan = [("K-alpha", 1), ("K-alpha", 2), ("K-alpha", 3),
            ("K-beta", 1), ("K-beta", 2), ("K-beta", 3)]
    for i, (line, order) in enumerate(plan, start=2):
        lit = C["Mo_Kalpha"] if line == "K-alpha" else C["Mo_Kbeta"]
        ws2.cell(row=i, column=1, value=line)
        ws2.cell(row=i, column=2, value=order)
        ws2.cell(row=i, column=3, value="=%s" % lit).fill = CALC_FILL
        ws2.cell(row=i, column=4, value=None)       # written by 02_exp1_bragg.py
        ws2.cell(row=i, column=5,
                 value="=DEGREES(ASIN(B%d*C%d/(2*%s)))" % (i, i, C["d_NaCl"])).fill = CALC_FILL
        ws2.cell(row=i, column=6,
                 value="=B%d*C%d/(2*SIN(RADIANS(D%d)))" % (i, i, i)).fill = CALC_FILL
        ws2.cell(row=i, column=7,
                 value="=100*(F%d-%s)/%s" % (i, C["d_NaCl"], C["d_NaCl"])).fill = CALC_FILL
    r = len(plan) + 3
    ws2.cell(row=r, column=5, value="mean d / pm:").font = BOLD
    ws2.cell(row=r, column=6, value="=AVERAGE(F2:F%d)" % (len(plan) + 1)).fill = CALC_FILL
    ws2.cell(row=r + 1, column=5, value="deviation / %:").font = BOLD
    ws2.cell(row=r + 1, column=6,
             value="=100*(F%d-%s)/%s" % (r, C["d_NaCl"], C["d_NaCl"])).fill = CALC_FILL
    note(ws2, r + 3, "beta_measured is written by 02_exp1_bragg.py (parabolic interpolation through "
                     "the three points around each peak of the mean spectrum). All other cells are formulas.")
    path = OUT / "exp1_full_runs.xlsx"
    wb.save(path)
    return path, len(runs), n


# --------------------------------------------------------------------- exp 1, Duane-Hunt scans
def voltage_sheet_layout(n_points):
    """Row numbers of the analysis block on a voltage sheet (identical on every sheet)."""
    bg_label = n_points + 4
    return {
        "background": bg_label + 1,       # value sits in column B
        "fit_label": bg_label + 3,
        "slope": bg_label + 4,
        "intercept": bg_label + 5,
        "lambda_min": bg_label + 6,
        "lambda_theory": bg_label + 7,
        "deviation": bg_label + 8,
        "U": bg_label + 9,
        "dt": bg_label + 10,
        "I": bg_label + 11,
    }


def build_exp1_short():
    volt_dirs = sorted((ROOT / "exp1" / "short_runs").iterdir(),
                       key=lambda p: float(p.name.split()[0]))
    wb = Workbook()
    wb.remove(wb.active)
    _, C = constants_sheet(wb)
    summary = wb.create_sheet("summary")
    sheets = []

    for vd in volt_dirs:
        U = float(vd.name.split()[0])
        runs = [read_xry(f) for f in sorted(vd.glob("*.xry"))]
        name = "%.0fkV" % U
        ws = wb.create_sheet(name)
        grid, aligned = align_runs(runs)
        n = len(grid)
        L = voltage_sheet_layout(n)
        sheets.append((U, name, L))

        labels = (["beta / deg", "lambda / pm"]
                  + ["R run%d / s^-1" % (i + 1) for i in range(len(runs))]
                  + ["R mean / s^-1", "net rate / s^-1", "",
                     "lambda fitted / pm", "net fitted / s^-1"])
        header(ws, 1, labels, [12, 13] + [15] * len(runs) + [15, 15, 3, 18, 18])
        c0, c1 = 3, 2 + len(runs)
        mean_col = get_column_letter(c1 + 1)
        for i in range(n):
            r = i + 2
            ws.cell(row=r, column=1, value=grid[i])
            ws.cell(row=r, column=2, value=lam_formula("A%d" % r, C["d_NaCl"])).fill = CALC_FILL
            for j in range(len(runs)):
                ws.cell(row=r, column=c0 + j, value=aligned[j][i])
            ws.cell(row=r, column=c1 + 1,
                    value="=AVERAGE(%s%d:%s%d)" % (get_column_letter(c0), r,
                                                   get_column_letter(c1), r)).fill = CALC_FILL
            ws.cell(row=r, column=c1 + 2,
                    value="=%s%d-$B$%d" % (mean_col, r, L["background"])).fill = CALC_FILL
        ws.freeze_panes = "A2"

        ws.cell(row=L["background"] - 1, column=1, value="background / s^-1").font = BOLD
        ws.cell(row=L["background"], column=1,
                value="= mean of the first %d points" % N_BACKGROUND).font = ITALIC
        ws.cell(row=L["background"], column=2,
                value="=AVERAGE(%s2:%s%d)" % (mean_col, mean_col, N_BACKGROUND + 1)).fill = CALC_FILL

        ws.cell(row=L["fit_label"], column=1, value="onset straight-line fit").font = BOLD
        fit_rng = "I2:I%d" % (FIT_ROWS + 1), "J2:J%d" % (FIT_ROWS + 1)
        block = [
            (L["slope"], "slope m / s^-1 pm^-1", "=SLOPE(%s,%s)" % (fit_rng[1], fit_rng[0])),
            (L["intercept"], "intercept c / s^-1", "=INTERCEPT(%s,%s)" % (fit_rng[1], fit_rng[0])),
            (L["lambda_min"], "lambda_min = -c/m / pm",
             "=-B%d/B%d" % (L["intercept"], L["slope"])),
            (L["lambda_theory"], "lambda_min theory = hc/eU / pm",
             "=%s/B%d" % (C["hc_over_e"], L["U"])),
            (L["deviation"], "deviation / %",
             "=100*(B%d-B%d)/B%d" % (L["lambda_min"], L["lambda_theory"], L["lambda_theory"])),
            (L["U"], "U / kV", U),
            (L["dt"], "dt / s per angular step", runs[0]["dt"]),
            (L["I"], "I / mA", runs[0]["I"]),
        ]
        for row, lbl, formula in block:
            ws.cell(row=row, column=1, value=lbl)
            cell = ws.cell(row=row, column=2, value=formula)
            cell.fill = CALC_FILL if isinstance(formula, str) else CONST_FILL
        ws.cell(row=L["I"] + 1, column=1, value="angular range used / deg")
        ws.cell(row=L["I"] + 1, column=2,
                value="%.2f - %.2f" % (grid[0], grid[-1])).fill = CONST_FILL
        note(ws, L["I"] + 3,
             "Columns I and J hold the points selected for the onset fit; 03_exp1_duane_hunt.py "
             "writes them. The straight line is Excel's own SLOPE/INTERCEPT, so the regression can "
             "be checked here. lambda_min is that line's x-intercept.")

    header(summary, 1, ["U / kV", "1/U / kV^-1", "lambda_min / pm", "lambda_min theory / pm",
                        "deviation / %", "x = 1/U", "y = lambda_min"],
           [10, 14, 17, 21, 14, 13, 15])
    for i, (U, name, L) in enumerate(sheets, start=2):
        summary.cell(row=i, column=1, value=U)
        summary.cell(row=i, column=2, value="=1/A%d" % i).fill = CALC_FILL
        summary.cell(row=i, column=3,
                     value="='%s'!$B$%d" % (name, L["lambda_min"])).fill = CALC_FILL
        summary.cell(row=i, column=4, value="=%s/A%d" % (C["hc_over_e"], i)).fill = CALC_FILL
        summary.cell(row=i, column=5, value="=100*(C%d-D%d)/D%d" % (i, i, i)).fill = CALC_FILL
        summary.cell(row=i, column=6, value="=B%d" % i).fill = CALC_FILL
        summary.cell(row=i, column=7, value="=C%d" % i).fill = CALC_FILL
    last = len(sheets) + 1
    r = last + 3
    blk = [
        ("Duane-Hunt:  lambda_min = A / U, straight line through the origin", None),
        ("A = SUMPRODUCT(x,y) / SUMPRODUCT(x,x)   / pm kV",
         "=SUMPRODUCT(F2:F%d,G2:G%d)/SUMPRODUCT(F2:F%d,F2:F%d)" % (last, last, last, last)),
        ("h = A * 1E-9 * e / c   / J s", "=B%d*1E-9*%s/%s" % (r + 1, C["e_charge"], C["c_light"])),
        ("h (CODATA, exact)   / J s", "=%s" % C["h_CODATA"]),
        ("deviation / %", "=100*(B%d-B%d)/B%d" % (r + 2, r + 3, r + 3)),
        ("", None),
        ("unconstrained check: slope and intercept both free", None),
        ("slope / pm kV", "=SLOPE(G2:G%d,F2:F%d)" % (last, last)),
        ("intercept / pm", "=INTERCEPT(G2:G%d,F2:F%d)" % (last, last)),
        ("R^2", "=RSQ(G2:G%d,F2:F%d)" % (last, last)),
    ]
    for k, (lbl, formula) in enumerate(blk):
        cell = summary.cell(row=r + k, column=1, value=lbl)
        if formula is None:
            cell.font = BOLD
        else:
            summary.cell(row=r + k, column=2, value=formula).fill = CALC_FILL
    summary.column_dimensions["A"].width = 56
    summary.column_dimensions["B"].width = 20
    note(summary, r + len(blk) + 1,
         "Duane-Hunt requires the line to pass through the origin. A non-zero intercept in the "
         "unconstrained check therefore signals a systematic offset in lambda_min.")
    path = OUT / "exp1_short_runs.xlsx"
    wb.save(path)
    return path, len(sheets)


# --------------------------------------------------------------------- exp 2, transmission
FOIL_PLAN = {
    "Zr": ("exp2/Zr", "10s_*.xry", "ref2",
           "10 s scans; reference ref2 was recorded immediately before them"),
    "In": ("exp2/In", "10s_*.xry", "ref1",
           "10 s scans; reference ref1 was recorded immediately before them"),
    "Mo": ("exp2/Mo", "5s_*.xry", "raw5_mean",
           "5 s scans; reference is the mean of the three 5 s reference scans"),
    "Ag": ("exp2/Ag", "5s_*.xry", "raw5_mean",
           "5 s scans; reference is the mean of the three 5 s reference scans"),
}
REF_COL = {"ref1": "C", "ref2": "D", "raw5_mean": "H"}


def build_exp2():
    ref1 = read_xry(ROOT / "exp2/ref_30_9_26/ref1_suggested_params_10s.xry")
    ref2 = read_xry(ROOT / "exp2/ref_30_9_26/ref2_suggested_params_10s.xry_before_Zr.xry")
    raw5 = [read_xry(f) for f in sorted((ROOT / "exp2" / "raw").glob("*.xry"))]
    grid = [round(b, 2) for b in ref2["beta"]]          # 3.80-8.00 deg, shared by every foil scan

    def on_grid(run):
        lookup = {round(b, 2): v for b, v in zip(run["beta"], run["rate"])}
        return [lookup.get(b) for b in grid]

    wb = Workbook()
    wb.remove(wb.active)
    extra = [("lamK_lit_%s" % el, HC_OVER_E / kev, "pm",
              "%s K edge, from E_K = %s keV" % (el, kev)) for el, kev in K_EDGE_KEV.items()]
    _, C = constants_sheet(wb, extra)

    ws = wb.create_sheet("references")
    header(ws, 1, ["beta / deg", "lambda / pm", "ref1 (10 s) / s^-1", "ref2 (10 s) / s^-1",
                   "raw 5 s run1", "raw 5 s run2", "raw 5 s run3", "raw 5 s mean / s^-1",
                   "ref2 / ref1"], [12, 13, 18, 18, 14, 14, 14, 18, 12])
    g1, g2 = on_grid(ref1), on_grid(ref2)
    g5 = [on_grid(r) for r in raw5]
    for i, b in enumerate(grid):
        r = i + 2
        ws.cell(row=r, column=1, value=b)
        ws.cell(row=r, column=2, value=lam_formula("A%d" % r, C["d_NaCl"])).fill = CALC_FILL
        ws.cell(row=r, column=3, value=g1[i])
        ws.cell(row=r, column=4, value=g2[i])
        for j in range(3):
            ws.cell(row=r, column=5 + j, value=g5[j][i])
        ws.cell(row=r, column=8, value="=AVERAGE(E%d:G%d)" % (r, r)).fill = CALC_FILL
        ws.cell(row=r, column=9, value="=IF(C%d>0,D%d/C%d,\"\")" % (r, r, r)).fill = CALC_FILL
    ws.freeze_panes = "A2"
    note(ws, len(grid) + 3,
         "ref1 was recorded before the In scans, ref2 after them and before the Zr scans. The "
         "ref2/ref1 column shows how far the tube output drifted in between, which is why each "
         "foil is divided by the reference recorded next to it.")

    for el, (folder, pattern, refname, desc) in FOIL_PLAN.items():
        runs = [read_xry(f) for f in sorted((ROOT / folder).glob(pattern))]
        ws = wb.create_sheet(el)
        nrun = len(runs)
        labels = (["beta / deg", "lambda / pm"]
                  + ["R run%d / s^-1" % (i + 1) for i in range(nrun)]
                  + ["R mean / s^-1", "R reference / s^-1", "T = R / R_ref"])
        header(ws, 1, labels, [12, 13] + [15] * nrun + [15, 19, 15])
        gr = [on_grid(r) for r in runs]
        c1 = 2 + nrun
        mean_col = get_column_letter(c1 + 1)
        ref_col = get_column_letter(c1 + 2)
        for i, b in enumerate(grid):
            r = i + 2
            ws.cell(row=r, column=1, value=b)
            ws.cell(row=r, column=2, value=lam_formula("A%d" % r, C["d_NaCl"])).fill = CALC_FILL
            for j in range(nrun):
                ws.cell(row=r, column=3 + j, value=gr[j][i])
            ws.cell(row=r, column=c1 + 1,
                    value="=AVERAGE(C%d:%s%d)" % (r, get_column_letter(c1), r)).fill = CALC_FILL
            ws.cell(row=r, column=c1 + 2,
                    value="=references!%s%d" % (REF_COL[refname], r)).fill = CALC_FILL
            ws.cell(row=r, column=c1 + 3,
                    value="=IF(%s%d>0,%s%d/%s%d,\"\")" % (ref_col, r, mean_col, r, ref_col, r)
                    ).fill = CALC_FILL
        ws.freeze_panes = "A2"
        note(ws, len(grid) + 3,
             "%s (Z = %d): %s. Literature K edge %.2f pm (E_K = %s keV)."
             % (el, Z_NUMBER[el], desc, HC_OVER_E / K_EDGE_KEV[el], K_EDGE_KEV[el]))

    ws = wb.create_sheet("moseley")
    header(ws, 1, ["element", "Z", "lambda_K measured / pm", "lambda_K literature / pm",
                   "deviation / pm", "E_K measured / keV", "y = sqrt(1/lambda_K) / m^-0.5"],
           [10, 7, 22, 23, 15, 20, 28])
    order = ["Zr", "Mo", "Ag", "In"]
    for i, el in enumerate(order, start=2):
        ws.cell(row=i, column=1, value=el)
        ws.cell(row=i, column=2, value=Z_NUMBER[el])
        ws.cell(row=i, column=3, value=None)        # written by 04_exp2_moseley.py
        ws.cell(row=i, column=4, value="=%s" % C["lamK_lit_%s" % el]).fill = CALC_FILL
        ws.cell(row=i, column=5, value="=C%d-D%d" % (i, i)).fill = CALC_FILL
        ws.cell(row=i, column=6, value="=%s/C%d" % (C["hc_over_e"], i)).fill = CALC_FILL
        ws.cell(row=i, column=7, value="=SQRT(1/(C%d*1E-12))" % i).fill = CALC_FILL
    last = len(order) + 1
    r = last + 3
    blk = [
        ("Moseley:  sqrt(1/lambda_K) = sqrt(R) * (Z - sigma_K)", None),
        ("slope a / m^-0.5", "=SLOPE(G2:G%d,B2:B%d)" % (last, last)),
        ("intercept b / m^-0.5", "=INTERCEPT(G2:G%d,B2:B%d)" % (last, last)),
        ("R = a^2 / m^-1", "=B%d^2" % (r + 1)),
        ("sigma_K = -b/a", "=-B%d/B%d" % (r + 2, r + 1)),
        ("R_inf (CODATA) / m^-1", "=%s" % C["R_inf"]),
        ("deviation in R / %", "=100*(B%d-B%d)/B%d" % (r + 3, r + 5, r + 5)),
        ("R^2 of the fit", "=RSQ(G2:G%d,B2:B%d)" % (last, last)),
    ]
    for k, (lbl, formula) in enumerate(blk):
        cell = ws.cell(row=r + k, column=1, value=lbl)
        if formula is None:
            cell.font = BOLD
        else:
            ws.cell(row=r + k, column=2, value=formula).fill = CALC_FILL
    ws.column_dimensions["A"].width = 52
    ws.column_dimensions["B"].width = 20
    note(ws, r + len(blk) + 1,
         "lambda_K measured is written by 04_exp2_moseley.py (half-height crossing of the "
         "transmission step). The Moseley straight line is Excel's own SLOPE/INTERCEPT so the "
         "regression can be checked here.")
    path = OUT / "exp2_transmission.xlsx"
    wb.save(path)
    return path, len(grid)


if __name__ == "__main__":
    p, nr, npt = build_exp1_full()
    print("wrote %-34s %d runs x %d points" % (p.relative_to(ROOT), nr, npt))
    p, nv = build_exp1_short()
    print("wrote %-34s %d voltage sheets + summary" % (p.relative_to(ROOT), nv))
    p, ng = build_exp2()
    print("wrote %-34s references + 4 foils + moseley, %d points each" % (p.relative_to(ROOT), ng))
