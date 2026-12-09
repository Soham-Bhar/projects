"""
Overlapping Allan deviation for the phone IMU log.

Structure follows the algorithm as specified:

  1. load into a 2-D array: column 0 = timestamp, columns 1..3 = x, y, z
  2. sweep segment length m, log-spaced, while N/m >= 9
  3. use a running total (cumulative sum) so a segment average is a
     difference of two endpoints instead of a fresh sum
  4. Allan variance -> deviation for each m, stored in a 2-D result array
  5. tau = m / sampling_rate

Run:  python src/allan_plot.py
"""

import time
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

# --------------------------------------------------------------------------
# configuration
# --------------------------------------------------------------------------
ROOT = Path(__file__).resolve().parent.parent
XLSX = ROOT / "data.xlsx"
CACHE = ROOT / "data_cache.npz"
FIGDIR = ROOT / "figures"

TRIM_START, TRIM_END = 60.0, 24330.0     # seconds; see notes/03_dataset_triage.md
MIN_SEGMENTS = 9                          # stop when N/m drops below this
POINTS_PER_DECADE = 25


# --------------------------------------------------------------------------
# step 1 - load
# --------------------------------------------------------------------------
def load(force_reparse=False):
    """Return (accel, gyro), each a float64 array of shape (N, 4):
    column 0 = time in seconds, columns 1..3 = x, y, z.

    Accelerometer is m/s^2, gyroscope is rad/s.

    The two sensors are kept as separate arrays because phyphox gives each
    its own time column, and they are not identical: they disagree on 0.52%
    of samples, by at most one sample period. That is irrelevant here (each
    axis is analysed independently) but it would matter for dead reckoning,
    so they are not silently merged.

    Parsing the workbook takes ~66 s, so the result is cached as .npz.
    """
    if CACHE.exists() and not force_reparse:
        z = np.load(CACHE)
        return z["accel"], z["gyro"]

    print(f"parsing {XLSX.name} (~1 min, cached afterwards)...")
    t0 = time.perf_counter()
    acc_df = pd.read_excel(XLSX, sheet_name="Accelerometer", engine="openpyxl")
    gyr_df = pd.read_excel(XLSX, sheet_name="Gyroscope", engine="openpyxl")
    # float64 explicitly: float32 here would put the rounding floor above the
    # sensor noise we are trying to measure (see notes/01_stage1_allan.md 1.4)
    accel = acc_df.to_numpy(dtype=np.float64)
    gyro = gyr_df.to_numpy(dtype=np.float64)
    np.savez_compressed(CACHE, accel=accel, gyro=gyro)
    print(f"  parsed and cached in {time.perf_counter()-t0:.1f} s")
    return accel, gyro


def trim(data, t_start, t_end):
    """Keep rows with t_start <= time <= t_end.

    Trim HANDLING, and nothing else.

    Real handling occupies t = 0.25..0.53 s (setting the phone down) and
    t = 24334.95..24336.42 s (picking it up). It is unmistakable: |omega|
    reaches 12648 standard deviations there, while the largest excursion
    anywhere in between is 65. Allan variance is a mean of squares, so one
    unremoved sample of that size outweighs a million quiet ones.

    The margins here (60 s and 24330 s) are generous safety buffers around
    boundaries that are sharp to better than a second.

    What must NOT be trimmed is bias drift. The slow wander of the channel
    means over the record is not contamination -- it is the measurand. Allan
    deviation at long tau exists precisely to quantify it, so cutting the
    record to make the means look flatter would delete the signal.

    This distinction was tested rather than assumed. Splitting the record
    into nine consecutive 2400 s blocks and computing sigma(1 s), sigma(10 s)
    and sigma(100 s) for each, the first block sits at z = -0.09, -0.61 and
    -0.61 against the other eight: entirely unremarkable. There is no
    detectable warm-up transient. An earlier draft cut the first 2400 s for
    "thermal settling"; that discarded 11% of the data, cost 275 s of
    tau_max, and changed sigma by less than the statistical scatter
    everywhere it could be measured.
    """
    keep = (data[:, 0] >= t_start) & (data[:, 0] <= t_end)
    return data[keep]


def sample_interval(t):
    """tau0 from the timestamps, not from what the app was asked for.

    Uses the median because this log contains 1212 duplicate timestamps
    (the sensor hub quantises arrival times onto the 15 Hz grid), which drag
    the mean around. The median is unaffected by them.
    """
    return float(np.median(np.diff(t)))


# --------------------------------------------------------------------------
# step 2 - the segment lengths to sweep
# --------------------------------------------------------------------------
def segment_lengths(n_samples, points_per_decade=POINTS_PER_DECADE,
                    min_segments=MIN_SEGMENTS):
    """Log-spaced integer segment lengths m, from 1 up to N // min_segments.

    Log-spaced, not every integer: the plot's x-axis is logarithmic, so
    stepping m by 1 would crowd thousands of points into the last few
    percent of a decade while leaving the first decade with only the
    integers 1..10. ~25 per decade is plenty.

    np.unique is required, not optional: logspace returns repeats at the low
    end (1, 1, 1, 2, 2, 3, ...) because m must be a whole number of samples.
    """
    m_max = n_samples // min_segments
    count = max(2, int(round(points_per_decade * np.log10(m_max))))
    m = np.logspace(0, np.log10(m_max), count)
    return np.unique(np.floor(m).astype(np.int64))


# --------------------------------------------------------------------------
# steps 3 and 4 - the estimator
# --------------------------------------------------------------------------
def allan_deviation(x, tau0, ms):
    """Overlapping Allan deviation of signal x at each segment length in ms.

    THE RUNNING-TOTAL TRICK, which is the part worth staring at.

    Build the cumulative sum, scaled by tau0:

        theta[k] = tau0 * (x[0] + x[1] + ... + x[k-1]),   theta[0] = 0

    so theta has N+1 entries. The sum of any run of m samples starting at k
    is then theta[k+m] - theta[k], one subtraction regardless of how long
    the run is. Dividing by tau = m*tau0 turns that sum into the segment
    AVERAGE -- which answers the question of how the running total handles
    m > 1. It needs no special case: the division by tau does the averaging.

        average of segment starting at k  =  (theta[k+m] - theta[k]) / tau

    The difference between two adjacent segment averages is therefore

        (theta[k+2m] - theta[k+m])/tau - (theta[k+m] - theta[k])/tau
          = (theta[k+2m] - 2*theta[k+m] + theta[k]) / tau

    which is the second difference appearing below. OVERLAPPING means k runs
    over every sample index, not in steps of m, so nearly every sample starts
    a segment. That gives ~N comparisons instead of ~N/m, for the same answer
    with far less scatter.

    Allan variance is then half the mean of the squared differences. The
    factor of 1/2 is there because a difference of two noisy averages is
    twice as noisy as one average, and we want to quote the uncertainty of a
    single tau-long average.
    """
    x = np.asarray(x, dtype=np.float64)

    # Remove the mean before integrating. This changes the result by nothing
    # at all -- the second difference annihilates anything linear in k, and a
    # constant offset in x is exactly a linear term in theta -- but it keeps
    # theta small instead of letting it climb to ~2.8e5 on the 9.81 m/s^2
    # channel. Remove the mean ONLY: a linear detrend would delete the genuine
    # rate-ramp term, which is real physics.
    x = x - x.mean()

    theta = np.concatenate(([0.0], np.cumsum(x) * tau0))
    n_theta = theta.size                       # = N + 1

    sigma = np.full(ms.size, np.nan)
    for i, m in enumerate(ms):
        n_terms = n_theta - 2 * m              # how many starting indices fit
        if n_terms < 1:
            continue
        # Explicit start:stop slices, never negative indices -- this is where
        # off-by-one errors live. All three slices have length n_terms.
        d = (theta[2 * m: 2 * m + n_terms]
             - 2.0 * theta[m: m + n_terms]
             + theta[0: n_terms])
        tau = m * tau0
        sigma[i] = np.sqrt((d * d).sum() / (2.0 * tau * tau * n_terms))
    return sigma





def edf(n_samples, ms):
    """Equivalent degrees of freedom, white-noise approximation.

    The estimate at each tau is a chi-squared variable; edf ~ 1.5*N/m holds
    to about 8% over four decades for the overlapping estimator. The
    fractional uncertainty on sigma is then 1/sqrt(2*edf) -- about 0.6% at
    tau = 1 s and 19% at the right-hand end, which is why the sweep stops
    where it does.
    """
    return 1.5 * n_samples / ms


# --------------------------------------------------------------------------
# step 5 - assemble the results table
# --------------------------------------------------------------------------
def allan_table(data, tau0, ms):
    """Run the estimator on columns 1..3 and return a (len(ms), 4) array:
    column 0 = tau in seconds, columns 1..3 = Allan deviation of x, y, z.

    Mirrors the input layout: time first, then the three axes.
    """
    out = np.empty((ms.size, 4), dtype=np.float64)
    out[:, 0] = ms * tau0                      # tau = m / sampling_rate
    for axis in range(3):
        out[:, axis + 1] = allan_deviation(data[:, axis + 1], tau0, ms)
    return out


# --------------------------------------------------------------------------
# plotting
# --------------------------------------------------------------------------
def plot(acc_tab, gyr_tab, n_acc, n_gyr, outfile):
    fig, axes = plt.subplots(2, 1, figsize=(8.5, 9.5), sharex=True)
    labels = ["x", "y", "z"]
    colours = ["#1f77b4", "#d62728", "#2ca02c"]

    panels = [
        (axes[0], acc_tab, n_acc, "Accelerometer", r"$\sigma(\tau)$  [m s$^{-2}$]"),
        (axes[1], gyr_tab, n_gyr, "Gyroscope", r"$\sigma(\tau)$  [rad s$^{-1}$]"),
    ]

    for ax, tab, n, title, ylabel in panels:
        tau = tab[:, 0]
        rel = 1.0 / np.sqrt(2.0 * edf(n, tau / tau[0]))   # fractional error
        for axis in range(3):
            s = tab[:, axis + 1]
            ax.loglog(tau, s, "-", color=colours[axis], lw=1.4,
                      label=f"{labels[axis]}-axis")
            ax.fill_between(tau, s * (1 - rel), s * (1 + rel),
                            color=colours[axis], alpha=0.15, lw=0)
        # This figure is deliberately PLAIN: measured curves and confidence
        # bands only, no fitted lines and no markers. Nothing on it is a
        # model -- it is the data. The annotated version with the real
        # fitted regions is produced by extract.py, which is where the fits
        # actually live.
        ax.set_title(title, loc="left", fontsize=11, weight="bold")
        ax.set_ylabel(ylabel)
        ax.grid(True, which="both", alpha=0.25, lw=0.5)
        ax.legend(frameon=False, fontsize=9, loc="lower left")

    axes[1].set_xlabel(r"averaging time  $\tau$  [s]")
    fig.suptitle("Overlapping Allan deviation — OnePlus CPH2691, "
                 "TDK-InvenSense ICM-456xx", fontsize=12, y=0.98)
    fig.tight_layout(rect=(0, 0, 1, 0.97))
    outfile.parent.mkdir(exist_ok=True)
    fig.savefig(outfile, dpi=150)
    print(f"wrote {outfile}")
    return fig


# --------------------------------------------------------------------------
def main():
    accel, gyro = load()
    accel = trim(accel, TRIM_START, TRIM_END)
    gyro = trim(gyro, TRIM_START, TRIM_END)

    tau0_a = sample_interval(accel[:, 0])
    tau0_g = sample_interval(gyro[:, 0])
    print(f"accel: N={len(accel)}  tau0={tau0_a:.6f}s  ({1/tau0_a:.4f} Hz)")
    print(f"gyro : N={len(gyro)}  tau0={tau0_g:.6f}s  ({1/tau0_g:.4f} Hz)")

    ms_a = segment_lengths(len(accel))
    ms_g = segment_lengths(len(gyro))
    print(f"sweeping {ms_a.size} segment lengths, m = {ms_a[0]} .. {ms_a[-1]}"
          f"  (tau = {ms_a[0]*tau0_a:.3f} .. {ms_a[-1]*tau0_a:.0f} s)")

    t0 = time.perf_counter()
    acc_tab = allan_table(accel, tau0_a, ms_a)
    gyr_tab = allan_table(gyro, tau0_g, ms_g)
    print(f"six channels swept in {time.perf_counter()-t0:.2f} s")

    # cross-check: the simple non-overlapping version must agree
    check = allan_deviation_nonoverlapping(gyro[:, 3], tau0_g, ms_g)
    both = np.isfinite(check) & np.isfinite(gyr_tab[:, 3])
    mid = both & (gyr_tab[:, 0] > 1) & (gyr_tab[:, 0] < 200)
    rel = np.abs(check[mid] - gyr_tab[mid, 3]) / gyr_tab[mid, 3]
    print(f"cross-check vs non-overlapping (gyro z, 1 s < tau < 200 s): "
          f"max {rel.max()*100:.1f}%, median {np.median(rel)*100:.1f}%")

    np.savetxt(ROOT / "figures" / "allan_accel.csv", acc_tab, delimiter=",",
               header="tau_s,sigma_x,sigma_y,sigma_z", comments="")
    np.savetxt(ROOT / "figures" / "allan_gyro.csv", gyr_tab, delimiter=",",
               header="tau_s,sigma_x,sigma_y,sigma_z", comments="")

    plot(acc_tab, gyr_tab, len(accel), len(gyro),
         FIGDIR / "allan_deviation.png")


if __name__ == "__main__":
    FIGDIR.mkdir(exist_ok=True)
    main()
