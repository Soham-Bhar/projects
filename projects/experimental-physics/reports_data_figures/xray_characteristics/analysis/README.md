# X-ray characteristics — analysis

Raw instrument files (`.xry`) → Excel workbooks → fits, results and figures.

```bash
python analysis/scripts/run_all.py
```

Steps must run in that order: step 1 rebuilds the workbooks from the `.xry` files and
clears the cells that steps 2–4 fill in.

## What lives where

| Path | Contents |
|---|---|
| `data_excel/` | the data as Excel, with the simple arithmetic as **live formulas** |
| `analysis/scripts/` | the converter and the three analysis scripts |
| `analysis/results/` | one CSV and one plain-text summary per experiment |
| `analysis/plots/` | the four figures |

## Division of labour

**Excel does the arithmetic you can check by eye.** Every cell shaded green is a live
formula, so the chain

```
beta → lambda = 2 d sin(beta) → mean of runs → background → net rate → transmission
```

can be followed cell by cell, and the final straight-line fits are Excel's own
`SLOPE` / `INTERCEPT` / `SUMPRODUCT`. Cells shaded yellow are input constants, all
gathered on each workbook's `constants` sheet.

**Python does the point selection and the plotting.** Deciding *which* points belong
to a bremsstrahlung onset or to a K edge is the only judgement in the analysis, so it
is done in code and written back into the workbook, where Excel then re-does the
regression on exactly those points. The two agree by construction.

Python never reads a formula result — openpyxl cannot evaluate formulas, so the
scripts read only the raw angle and counting-rate columns and recompute the derived
quantities with the same expressions. The Excel formulas are for human checking.

## Methods

Nothing here fits a curve shape. Both experiments reduce to a straight line.

**Experiment 1(i) — NaCl spacing.** Average the three survey scans; find every local
maximum standing clearly above its surroundings; refine each peak angle with a
three-point parabola; identify each as Mo Kα or Kβ in order *n* by the nearest Bragg
angle; `d = n λ_lit / (2 sin β)`.

**Experiment 1(ii) — Duane–Hunt.** Background is the mean of the first 5 points,
which sit below λ_min where no bremsstrahlung can exist. A point counts as signal once
its net rate carries ≥ 50 counts in the dwell time (≈ 7σ Poisson, so it cannot fire on
a background fluctuation). One least-squares line through the **first 5 such points** —
only the earliest points, because the bremsstrahlung rises linearly just above the
limit and then bends over. λ_min is that line's x-intercept. Then `λ_min = A/U` through
the origin, and `h = A e / c`.

**Experiment 2 — Moseley.** Each foil is divided by the reference recorded next to it
in time (In by ref1, Zr by ref2, Mo and Ag by the mean of the three 5 s references),
because the tube output changed by about 10 % between the In block and the Zr block.
The K edge is the largest single step up in T — found with no prior knowledge of where
it should be, and for all four foils it lands on the edge — then the half-height
crossing between the mean of the 3 points before the step and the 3 after it.
Finally an ordinary least-squares line of `√(1/λ_K)` against *Z*, giving `R = a²` and
`σ_K = −b/a`.

## Settings

All in `scripts/constants.py`, in one place:

| Name | Value | Meaning |
|---|---|---|
| `N_BACKGROUND` | 5 | points averaged for the background |
| `ONSET_MIN_COUNTS` | 50 | net counts a point needs to count as signal |
| `ONSET_N_FIT` | 5 | points fitted on the onset |
| `EDGE_N_SIDE` | 3 | points averaged either side of a K edge |

`analysis/results/exp1_duane_hunt_summary.txt` ends with a table of *h* for other
choices of `ONSET_MIN_COUNTS` and `ONSET_N_FIT`, so the effect of the rule is visible
rather than assumed.

## Not yet included

Uncertainties. No error bars are plotted and no uncertainty is quoted anywhere —
the error parameters will be supplied separately and folded in afterwards.
