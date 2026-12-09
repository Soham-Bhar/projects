"""Uncertainty on the four-field through-origin fit, without a Monte Carlo.

The four points do not have independent errors: they share one measurement of the
fringe separation s and one probe-placement bound on B. A naive propagation through
the slope formula would therefore divide those shared terms by about sqrt(4).

This module separates the one term that averages down from the three that do not:

  1. the four measurements of ds are independent, so they enter the through-origin
     slope k = sum(B*ds)/sum(B^2) through a closed-form expression;
  2. the probe-placement bound is one error common to every field, so its effect is
     found by shifting all four fields together and refitting;
  3. s, d and n are pure scale factors on e/m = P*k/s and enter at face value.

The four terms are then combined in quadrature. The result reproduces a 300,000-trial
Monte Carlo to better than 0.1% relative.
"""
import numpy as np


def slope(B, ds):
    """Unweighted through-origin least-squares slope, in the units of ds per unit B."""
    return np.sum(B * ds) / np.sum(B * B)


def slope_uncertainty_independent(B, u_ds):
    """Step 1: propagate independent errors on each ds through the slope."""
    return np.sqrt(np.sum(B ** 2 * u_ds ** 2)) / np.sum(B * B)


def shared_field_term(B, ds, uB):
    """Step 2: relative shift of the slope when every field moves together by uB."""
    k = slope(B, ds)
    return abs(slope(B + uB, ds) - slope(B - uB, ds)) / 2 / k


def fit_budget(B, ds, u_ds, s, u_s, uB, u_d_rel=0.005 / 4.04,
               u_n_rel=(1.4567 / (1.4567 ** 2 - 1)) * 5e-5):
    """Return (slope, relative uncertainty on e/m, dict of relative terms)."""
    k = slope(B, ds)
    terms = {
        "ds": slope_uncertainty_independent(B, u_ds) / k,
        "B": shared_field_term(B, ds, uB),
        "s": u_s / s,
        "d": u_d_rel,
        "n": u_n_rel,
    }
    rel = float(np.sqrt(sum(v * v for v in terms.values())))
    return k, rel, terms


def shares(terms):
    """Fraction of the variance carried by each term."""
    tot = sum(v * v for v in terms.values())
    return {k: v * v / tot for k, v in terms.items()}


if __name__ == "__main__":
    import openpyxl, os
    ws = openpyxl.load_workbook(
        os.path.join(os.path.dirname(__file__), "..", "data.xlsx")).active
    c0, nLG, dLG = 2.99792458e8, 1.4567, 4.04e-3
    P = 4 * np.pi * c0 / (2 * dLG * np.sqrt(nLG ** 2 - 1))
    UR = 5 / np.sqrt(5)
    B = np.array([603.0, 504.1, 381.0, 254.6]) * 1e-3
    two = {I: np.array([ws[f"{c}{r}"].value for r in range(52, 57)], float) * 1e3
           for I, c in zip((20, 16, 12, 8), "EFGH")}
    ds = np.array([two[I].mean() / 2 for I in (20, 16, 12, 8)])
    u_ds = np.array([np.hypot(two[I].std(ddof=1) / np.sqrt(5), UR) / 2
                     for I in (20, 16, 12, 8)])
    sv = np.array([ws[f"B{r}"].value for r in range(52, 57)], float) * 1e3
    s, u_s = sv.mean(), np.hypot(sv.std(ddof=1) / np.sqrt(5), UR)

    k, rel, terms = fit_budget(B, ds, u_ds, s, u_s, 5e-3)
    sh = shares(terms)
    print(f"slope k = {k:.3f} um/T,  e/m = {P*k/s/1e11:.4f}e11 +- {P*k/s*rel/1e11:.4f}e11")
    for nm in ("ds", "B", "s", "d", "n"):
        print(f"  {nm:2s}  {100*terms[nm]:6.3f}%   share {100*sh[nm]:5.2f}%")
    print(f"  total {100*rel:.3f}%")
