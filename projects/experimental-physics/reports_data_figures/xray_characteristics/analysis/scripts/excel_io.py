"""Helpers for reading the workbooks in data_excel/ and writing results back into them.

Important: openpyxl cannot evaluate formulas.  A workbook written by
01_xry_to_excel.py and never opened in Excel has no cached formula results, so
these helpers read only the columns that hold *raw numbers* (angle and counting
rate) and recompute the derived quantities in Python using the same expressions
the Excel formulas use.  The Excel formulas exist so a human can check the
arithmetic; Python never depends on them.
"""
import sys
from pathlib import Path

from openpyxl import load_workbook

sys.path.insert(0, str(Path(__file__).parent))
from constants import D_NACL

ROOT = Path(__file__).resolve().parents[2]
XL = ROOT / "data_excel"


def open_wb(name):
    return load_workbook(XL / name, data_only=False)


def column(ws, col, first_row, n):
    """Read n values down one column, starting at first_row."""
    return [ws.cell(row=first_row + i, column=col).value for i in range(n)]


def n_data_rows(ws, col=1):
    """Count the contiguous numeric rows under the header in `col`."""
    n = 0
    while True:
        v = ws.cell(row=2 + n, column=col).value
        if not isinstance(v, (int, float)):
            return n
        n += 1


def read_spectra(ws, n_runs):
    """Return (beta, [run1, run2, ...], mean) from a data sheet.

    Layout written by 01_xry_to_excel.py: col 1 = beta, cols 3.. = the runs.
    """
    n = n_data_rows(ws)
    beta = column(ws, 1, 2, n)
    runs = [column(ws, 3 + j, 2, n) for j in range(n_runs)]
    mean = [sum(vals) / len(vals) for vals in zip(*runs)]
    return beta, runs, mean


def count_runs(ws):
    """How many 'R runN' columns a sheet has, from its header row."""
    j = 3
    n = 0
    while True:
        v = ws.cell(row=1, column=j).value
        if isinstance(v, str) and v.startswith("R run"):
            n += 1
            j += 1
        else:
            return n


def find_label(ws, text, col=1):
    """Row number whose cell in `col` equals `text` exactly."""
    for r in range(1, ws.max_row + 1):
        if ws.cell(row=r, column=col).value == text:
            return r
    raise KeyError("%s: label %r not found" % (ws.title, text))


def label_value(ws, text, col=1):
    """The value sitting in column B next to the row labelled `text`."""
    return ws.cell(row=find_label(ws, text, col), column=col + 1).value


def bragg_lambda(beta_deg, d=D_NACL):
    """lambda = 2 d sin(beta), identical to the Excel formula."""
    from math import radians, sin
    return 2.0 * d * sin(radians(beta_deg))


def lambdas(beta):
    return [bragg_lambda(b) for b in beta]
