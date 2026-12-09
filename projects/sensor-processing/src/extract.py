"""
Stage 1 coefficient extraction: read the five noise processes off the Allan
deviation curves.

Two independent routes, which must agree:
  A. region detection + slope-FIXED fits  (the classic procedure)
  B. a weighted non-negative least squares fit of the whole 5-term model

Error bars come from splitting the record into blocks and re-running the whole
extraction on each. That spread includes real non-stationarity, which the
chi-squared interval does not.

Run:  python src/extract.py
"""

import numpy as np

from allan_plot import (load, trim, sample_interval, segment_lengths,
                        allan_deviation, edf, TRIM_START, TRIM_END, ROOT)

DEG = 180.0 / np.pi
SIGMA_B = np.sqrt(2.0 * np.log(2.0) / np.pi)      # 0.664285, the flicker constant

# IEEE 952 forms, sigma(tau) for each process:
#   quantisation   Q : sqrt(3) Q / tau          slope -1
#   random walk    N : N / sqrt(tau)            slope -1/2
#   bias instab.   B : SIGMA_B * B              slope  0
#   rate rand walk K : K sqrt(tau/3)            slope +1/2
#   rate ramp      R : R tau / sqrt(2)          slope +1
BASIS = {
    "Q": (-1.0, lambda t: 3.0 / t ** 2),
    "N": (-0.5, lambda t: 1.0 / t),
    "B": (0.0, lambda t: np.full_like(t, SIGMA_B ** 2)),
    "K": (0.5, lambda t: t / 3.0),
    "R": (1.0, lambda t: t ** 2 / 2.0),
}


def local_slope(tau, sigma, window=11):
    """d log sigma / d log tau, from a sliding straight-line fit in log-log."""
    lt, ls = np.log(tau), np.log(sigma)
    n = len(lt)
    half = window // 2
    out = np.full(n, np.nan)
    for i in range(n):
        a, b = max(0, i - half), min(n, i + half + 1)
        if b - a >= 3 and np.all(np.isfinite(ls[a:b])):
            out[i] = np.polyfit(lt[a:b], ls[a:b], 1)[0]
    return out


def find_region(tau, slope, target, tol=0.1, min_decades=0.4):
    """Longest contiguous run where the local slope sits near `target`.

    Requires a minimum span before accepting, because a short arc of the
    right gradient is just noise.
    """
    ok = np.isfinite(slope) & (np.abs(slope - target) <= tol)
    best, cur = None, None
    for i, flag in enumerate(ok):
        if flag and cur is None:
            cur = i
        elif not flag and cur is not None:
            if best is None or (i - cur) > (best[1] - best[0]):
                best = (cur, i)
            cur = None
    if cur is not None and (best is None or (len(ok) - cur) > (best[1] - best[0])):
        best = (cur, len(ok))
    if best is None:
        return None
    lo, hi = best
    if np.log10(tau[hi - 1] / tau[lo]) < min_decades:
        return None
    return lo, hi


def fit_fixed_slope(tau, sigma, w, lo, hi, slope):
    """Fit log sigma = c + slope*log tau with the slope HELD FIXED.

    One free parameter instead of two. Far more stable than a free fit,
    because these regions are short and a free fit trades slope against
    intercept. Returns sigma evaluated at tau = 1 s.
    """
    s = slice(lo, hi)
    ww = w[s] / w[s].sum()
    return float(np.exp(np.sum(ww * (np.log(sigma[s]) - slope * np.log(tau[s])))))


def parabola_min(tau, sigma, factor=3.0):
    """Vertex of a parabola fitted to log sigma vs log tau near the minimum.

    Returns (tau_opt, sigma_min) or None when the minimum is not resolved:
    the curvature must be positive and the vertex must lie inside the fitted
    window, otherwise the curve has not genuinely turned over and quoting a
    number would be inventing one.
    """
    ok = np.isfinite(sigma)
    lt, ls = np.log(tau[ok]), np.log(sigma[ok])
    j = int(np.argmin(ls))
    if j < 2 or j > len(ls) - 3:
        return None
    win = np.abs(lt - lt[j]) < np.log(factor)
    if win.sum() < 5:
        return None
    a, b, c = np.polyfit(lt[win], ls[win], 2)
    if a <= 0:
        return None
    v = -b / (2 * a)
    if not (lt[win].min() < v < lt[win].max()):
        return None
    return float(np.exp(v)), float(np.exp(np.polyval([a, b, c], v)))


NNLS_TAU_MIN = 10.0


def nnls_fit(tau, sigma, dof, tau_min=NNLS_TAU_MIN):
    """Weighted non-negative least squares on the full 5-term model.

    sigma^2 is LINEAR in the squared coefficients, so this is a linear
    problem. var(sigma^2) ~ 2 sigma^4 / edf, so weight by sqrt(edf)/sigma^2.
    Non-negativity is physical: these are squared quantities.

    tau_min EXISTS BECAUSE THE MODEL IS WRONG BELOW IT. This sensor has a
    correlated-noise shoulder at short tau (local slope ~ -0.27, flatter
    than white noise) which none of the five IEEE processes can represent.
    Short-tau points carry the largest edf and therefore the largest weight,
    so an unrestricted fit is dragged badly off:

        gyro x ARW    region fit 1.45e-4
                      nnls, all tau      3.73e-5   <- 3.9x too small
                      nnls, tau > 10 s   1.30e-4
                      nnls, tau > 30 s   1.39e-4

    Restricting to the clean band reproduces the region fit. The original
    disagreement is not a bug to be hidden -- it is the evidence that the
    standard five-process model does not describe this sensor below ~10 s.
    """
    from scipy.optimize import nnls
    ok = np.isfinite(sigma) & (tau >= tau_min)
    t, s, d = tau[ok], sigma[ok], dof[ok]
    if t.size < 6:
        return {k: float("nan") for k in BASIS}
    A = np.column_stack([f(t) for _, f in BASIS.values()])
    w = np.sqrt(d) / s ** 2
    coef, _ = nnls(A * w[:, None], (s ** 2) * w)
    return {k: float(np.sqrt(v)) for k, v in zip(BASIS, coef)}


def extract_channel(tau, sigma, n_samples, tau0):
    """Run both routes on one channel. Returns a dict of results."""
    m = tau / tau0
    dof = edf(n_samples, m)
    slope = local_slope(tau, sigma)
    out = {"nnls": nnls_fit(tau, sigma, dof)}

    for name, (target, _) in BASIS.items():
        reg = find_region(tau, slope, target)
        if reg is None:
            out[name] = None
            out[name + "_band"] = None
            continue
        lo, hi = reg
        out[name + "_band"] = (tau[lo], tau[hi - 1])
        c = fit_fixed_slope(tau, sigma, dof, lo, hi, target)
        # convert "sigma at tau=1s on the fitted line" into the IEEE coefficient
        out[name] = {"Q": c / np.sqrt(3), "N": c, "B": c / SIGMA_B,
                     "K": c * np.sqrt(3), "R": c * np.sqrt(2)}[name]

    pm = parabola_min(tau, sigma)
    out["tau_opt"], out["sigma_min"] = (pm if pm else (None, None))
    out["B_from_min"] = (pm[1] / SIGMA_B) if pm else None
    out["last_tau"], out["last_sigma"] = tau[-1], sigma[-1]
    return out


def channel_table(data, tau0, label, n_blocks=4):
    """Full-record extraction plus block-to-block spread for error bars."""
    N = len(data)
    ms = segment_lengths(N)
    rows = {}
    for axis, axname in enumerate("xyz"):
        x = data[:, axis + 1]
        sigma = allan_deviation(x, tau0, ms)
        full = extract_channel(ms * tau0, sigma, N, tau0)

        blocks = []
        bn = N // n_blocks
        for b in range(n_blocks):
            xb = x[b * bn:(b + 1) * bn]
            msb = segment_lengths(len(xb))
            sb = allan_deviation(xb, tau0, msb)
            blocks.append(extract_channel(msb * tau0, sb, len(xb), tau0))
        rows[f"{label} {axname}"] = (full, blocks, ms * tau0, sigma)
    return rows


def spread(blocks, key):
    vals = [b[key] for b in blocks if b.get(key) is not None]
    if len(vals) < 2:
        return None
    return float(np.std(vals) / np.mean(vals))


def report(rows, kind):
    print(f"\n{'='*78}\n{kind}\n{'='*78}")
    for name, (full, blocks, _t, _s) in rows.items():
        print(f"\n--- {name} ---")
        for k in ("Q", "N", "B", "K", "R"):
            band = full.get(k + "_band")
            reg = full.get(k)
            nn = full["nnls"][k]
            sp = spread(blocks, k)
            if reg is None:
                print(f"   {k}: no region found           "
                      f"| nnls {nn:.4e}")
            else:
                sps = f" +/- {sp*100:4.1f}%" if sp else ""
                print(f"   {k}: {reg:.4e}{sps:<12s} over tau = "
                      f"{band[0]:.2f}-{band[1]:.0f} s | nnls {nn:.4e}")
        if full["tau_opt"]:
            print(f"   minimum: tau_opt = {full['tau_opt']:.1f} s, "
                  f"sigma_min = {full['sigma_min']:.4e}, "
                  f"B = {full['B_from_min']:.4e}")
        else:
            print(f"   minimum: NOT RESOLVED. sigma still "
                  f"{full['last_sigma']:.4e} at tau = {full['last_tau']:.0f} s "
                  f"(upper bound)")


def report_units(rows, kind):
    print(f"\n{kind} in reported units")
    if kind.startswith("GYRO"):
        hdr = "   channel   ARW [deg/sqrt(h)]   B [deg/h]        K [deg/h/sqrt(h)]   tau_opt"
        cN, cB, cK = DEG * 60, DEG * 3600, DEG * 3600 ** 1.5
    else:
        hdr = "   channel   VRW [(m/s)/sqrt(h)] B [mGal]         K [m/s/h^1.5]       tau_opt"
        cN, cB, cK = 60.0, 1e5, 3600 ** 1.5
    print(hdr)
    for name, (full, blocks, _t, _s) in rows.items():
        def fmt(val, conv, width, prec, tag=""):
            # A coefficient with no region is NOT determined. Print a dash,
            # never a zero -- a zero reads as a measurement.
            if val is None or not np.isfinite(val) or val == 0.0:
                return f"{'--'+tag:>{width}s}"
            return f"{val*conv:{width}.{prec}f}{tag}"

        if full["tau_opt"]:
            Bval, Btag, topt = full["B_from_min"], "", f"{full['tau_opt']:.0f} s"
        else:
            # no minimum: the last point is an upper bound on sigma_min
            Bval, Btag, topt = full["last_sigma"] / SIGMA_B, " UB", "none"

        Nval = full.get("N") if full.get("N") else None
        Kval = full.get("K") if full.get("K") else None
        print(f"   {name:9s} {fmt(Nval, cN, 15, 4)}   {fmt(Bval, cB, 10, 2, Btag)} "
              f"{fmt(Kval, cK, 15, 3)}      {topt}")


def plot_fitted(g_rows, a_rows, outfile):
    """The annotated figure: measured curves PLUS the real fitted lines.

    Every line drawn here comes from a fit that was actually performed --
    the slope is held at its theoretical value and the line is drawn only
    across the tau band where that slope was detected. Nothing is a
    decorative guide placed by eye.
    """
    import matplotlib.pyplot as plt
    fig, axes = plt.subplots(2, 1, figsize=(8.5, 9.5), sharex=True)
    colours = ["#1f77b4", "#d62728", "#2ca02c"]
    panels = [(axes[0], a_rows, "Accelerometer", r"$\sigma(\tau)$  [m s$^{-2}$]"),
              (axes[1], g_rows, "Gyroscope", r"$\sigma(\tau)$  [rad s$^{-1}$]")]

    for ax, rows, title, ylabel in panels:
        for i, (name, (full, blocks, tau, sigma)) in enumerate(rows.items()):
            col = colours[i]
            axname = name.split()[-1]
            ax.loglog(tau, sigma, "-", color=col, lw=1.4, label=f"{axname}-axis")

            for key, target, lbl in (("N", -0.5, r"$\tau^{-1/2}$"),
                                     ("B", 0.0, "flat"),
                                     ("K", 0.5, r"$\tau^{+1/2}$")):
                band = full.get(key + "_band")
                if band is None or full.get(key) is None:
                    continue
                lo, hi = band
                # reconstruct the fitted line from the coefficient.
                # Computed lazily: a dict literal would evaluate all three
                # branches, and the ones with no detected region are None.
                v = full[key]
                c1 = v if key == "N" else (v * SIGMA_B if key == "B"
                                           else v / np.sqrt(3))
                tg = np.array([lo, hi])
                ax.loglog(tg, c1 * tg ** target, "--", color=col, lw=2.2,
                          alpha=0.85, zorder=4)
                ax.axvspan(lo, hi, color=col, alpha=0.05, lw=0)

            if full["tau_opt"]:
                ax.plot(full["tau_opt"], full["sigma_min"], "o", ms=7,
                        color=col, mec="k", mew=0.8, zorder=6)
                ax.annotate(rf"$\tau_{{opt}}$={full['tau_opt']:.0f} s",
                            xy=(full["tau_opt"], full["sigma_min"]),
                            xytext=(6, -12), textcoords="offset points",
                            fontsize=8, color=col)
            else:
                ax.annotate("no minimum", xy=(tau[-1], sigma[-1]),
                            xytext=(-6, 6), textcoords="offset points",
                            fontsize=8, color=col, ha="right")

        ax.set_title(title, loc="left", fontsize=11, weight="bold")
        ax.set_ylabel(ylabel)
        ax.grid(True, which="both", alpha=0.25, lw=0.5)
        ax.legend(frameon=False, fontsize=9, loc="lower left")

    axes[1].set_xlabel(r"averaging time  $\tau$  [s]")
    fig.suptitle("Allan deviation with fitted noise regions\n"
                 "dashed segments are slope-fixed fits over detected bands",
                 fontsize=11, y=0.985)
    fig.tight_layout(rect=(0, 0, 1, 0.965))
    fig.savefig(outfile, dpi=150)
    print(f"\nwrote {outfile}")


def main():
    accel, gyro = load()
    accel = trim(accel, TRIM_START, TRIM_END)
    gyro = trim(gyro, TRIM_START, TRIM_END)
    tau0 = sample_interval(accel[:, 0])
    print(f"N = {len(accel)}, tau0 = {tau0:.6f} s, "
          f"tau_max = {segment_lengths(len(accel))[-1]*tau0:.0f} s")

    g_rows = channel_table(gyro, tau0, "gyro")
    a_rows = channel_table(accel, tau0, "accel")
    report(g_rows, "GYROSCOPE  (rad/s based)")
    report(a_rows, "ACCELEROMETER  (m/s^2 based)")
    report_units(g_rows, "GYROSCOPE")
    report_units(a_rows, "ACCELEROMETER")
    plot_fitted(g_rows, a_rows, ROOT / "figures" / "allan_deviation_fitted.png")


if __name__ == "__main__":
    main()
