"""
Stage 2: strapdown dead reckoning on the stationary log, and why it fails.

The phone never moved, so truth is zero. Whatever position comes out IS the
error -- measured, not modelled.

Pipeline per segment:
  1. static alignment: initial attitude from the accelerometer, gyro bias
     from the mean of a short calibration window
  2. propagate attitude by composing one quaternion per timestep
  3. rotate specific force into the navigation frame, subtract gravity
  4. integrate twice -> velocity, position
  5. repeat over many independent segments, take the RMS

Conventions: navigation frame is z-UP. A stationary accelerometer reads
f = (0, 0, +g) in the body frame when level. Quaternions are stored
scalar-first, (w, x, y, z), which is the navigation convention -- note this
is the OPPOSITE of scipy's as_quat() default.

Run:  python src/dead_reckon.py
"""

import time
from pathlib import Path

import numpy as np
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "data_cache.npz"
FIGDIR = ROOT / "figures"

TRIM_START, TRIM_END = 60.0, 24330.0
SEGMENT_SECONDS = 60.0      # length of each independent dead-reckoning run
CALIB_SECONDS = 30.0         # static alignment window at the start of each run
G_NOMINAL = 9.80665


# ==========================================================================
# quaternion utilities, scalar-first (w, x, y, z)
# ==========================================================================
def quat_mul(a, b):
    """Hamilton product a (x) b. Composing a rotation b ONTO a."""
    w1, x1, y1, z1 = a
    w2, x2, y2, z2 = b
    return np.array([
        w1 * w2 - x1 * x2 - y1 * y2 - z1 * z2,
        w1 * x2 + x1 * w2 + y1 * z2 - z1 * y2,
        w1 * y2 - x1 * z2 + y1 * w2 + z1 * x2,
        w1 * z2 + x1 * y2 - y1 * x2 + z1 * w2,
    ])


def quat_from_rotvec(v):
    """Quaternion from a rotation vector (axis * angle).

    THIS IS THE STEP THAT CAUSES CONFUSION, so read it carefully.

    The gyroscope gives an angular velocity VECTOR omega = (wx, wy, wz).
    Over a short time dt, omega*dt is a single rotation vector: its direction
    is the axis the body turned about, its length is how far it turned.
    That is ONE rotation, not three.

    Do NOT build three per-axis quaternions and multiply them together.
    Rotations do not commute, so x*y*z, z*y*x and y*x*z give three different
    answers -- at omega = (0.4, 0.3, 0.2) rad/s over 1 s they disagree with
    the correct result by 4.30, 4.56 and 4.66 degrees respectively. There is
    no 'right' ordering to pick, because the premise is wrong: the body did
    not perform three sequential axis rotations, it rotated once about the
    omega axis.
    """
    angle = np.linalg.norm(v)
    if angle < 1e-12:
        # Small-angle branch. Needed, not optional: with only ~15 distinct
        # gyro levels many samples are exactly zero, and axis = v/angle
        # would be 0/0. Here cos(a/2) ~ 1 and sin(a/2)/a ~ 1/2.
        return np.array([1.0, 0.5 * v[0], 0.5 * v[1], 0.5 * v[2]])
    half = 0.5 * angle
    s = np.sin(half) / angle
    return np.array([np.cos(half), s * v[0], s * v[1], s * v[2]])


def quat_to_matrix(q):
    """Rotation matrix C such that v_nav = C @ v_body."""
    w, x, y, z = q
    return np.array([
        [1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y)],
        [2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x)],
        [2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y)],
    ])


def quat_normalise(q):
    return q / np.linalg.norm(q)


# ==========================================================================
# data
# ==========================================================================
def load_merged():
    """Return (t, f_body, omega_body) on one common clock.

    The accelerometer and gyroscope have separate time columns that disagree
    on 0.52% of samples by at most one sample period (67 ms). That is the
    sensor hub quantising arrival times, not a real lag. Interpolating the
    gyro onto the accelerometer's timestamps removes the ambiguity.

    Interpolation is a filter, which mattered for the short-tau end of the
    Allan curve -- here it does not, because integration is itself a strong
    low-pass and the correction is sub-sample.
    """
    z = np.load(CACHE)
    acc, gyr = z["accel"], z["gyro"]
    for d in (acc, gyr):
        pass
    ka = (acc[:, 0] >= TRIM_START) & (acc[:, 0] <= TRIM_END)
    kg = (gyr[:, 0] >= TRIM_START) & (gyr[:, 0] <= TRIM_END)
    acc, gyr = acc[ka], gyr[kg]

    t = acc[:, 0]
    f = acc[:, 1:4]
    w = np.column_stack([np.interp(t, gyr[:, 0], gyr[:, i]) for i in (1, 2, 3)])
    return t, f, w


# ==========================================================================
# one dead-reckoning run
# ==========================================================================
def static_align(f_cal, w_cal):
    """Initial attitude from gravity, and the gyro bias to subtract.

    Attitude: the minimal rotation taking the measured mean specific-force
    direction onto nav-frame +z. Equivalent to roll and pitch with yaw = 0.
    Yaw is unobservable from gravity -- gravity says which way is down, not
    which way is north -- and for a stationary log it does not matter.

    Gyro bias: the mean over the calibration window. This mimics what a real
    system does before it starts moving (static alignment / initialisation).
    Removing the whole-log mean instead would delete the very drift we are
    trying to demonstrate; removing nothing would make the result dominated
    by a bias a real system would have calibrated out.
    """
    f_mean = f_cal.mean(axis=0)
    g_mag = np.linalg.norm(f_mean)
    u = f_mean / g_mag                      # body-frame direction of "up"
    zhat = np.array([0.0, 0.0, 1.0])

    axis = np.cross(u, zhat)
    s = np.linalg.norm(axis)
    if s < 1e-12:                           # already level
        q0 = np.array([1.0, 0.0, 0.0, 0.0])
    else:
        angle = np.arctan2(s, float(np.dot(u, zhat)))
        q0 = quat_from_rotvec(axis / s * angle)

    return quat_normalise(q0), g_mag, w_cal.mean(axis=0)


def dead_reckon(t, f, w, n_cal):
    """Propagate one segment. Returns (time_since_start, position_error).

    The calibration samples are used for alignment and then DISCARDED --
    dead reckoning starts at the end of the window, not at t = 0.

    Running through the calibration samples would make the error
    artificially small over that stretch, because the bias was estimated
    from exactly those samples. The result is a visible kink in the growth
    curve at t = calib_seconds, which is an artefact of the processing
    rather than anything about the sensor.
    """
    q, g_mag, w_bias = static_align(f[:n_cal], w[:n_cal])
    g_vec = np.array([0.0, 0.0, g_mag])

    t, f, w = t[n_cal:], f[n_cal:], w[n_cal:]
    n = len(t)
    a_nav = np.empty((n, 3))
    dt = np.diff(t, prepend=t[0] - (t[1] - t[0]))

    for k in range(n):
        # STEP 2: one quaternion per timestep, composed onto the running
        # attitude. q_{k+1} = q_k (x) dq, with dq built from omega*dt.
        if k > 0:
            dq = quat_from_rotvec((w[k] - w_bias) * dt[k])
            q = quat_normalise(quat_mul(q, dq))

        # STEP 3: rotate the whole specific-force VECTOR once, then remove
        # gravity. Not per-axis -- a rotation acts on the vector as a whole.
        a_nav[k] = quat_to_matrix(q) @ f[k] - g_vec

    # STEP 4: integrate twice. Trapezoid, starting from rest at the origin.
    tt = t - t[0]
    v = np.zeros((n, 3))
    p = np.zeros((n, 3))
    v[1:] = np.cumsum(0.5 * (a_nav[1:] + a_nav[:-1]) * dt[1:, None], axis=0)
    p[1:] = np.cumsum(0.5 * (v[1:] + v[:-1]) * dt[1:, None], axis=0)
    return tt, p


# ==========================================================================
# ensemble
# ==========================================================================
def ensemble(t, f, w, seg_seconds=SEGMENT_SECONDS, calib_seconds=CALIB_SECONDS):
    """Dead-reckon many independent segments and return the RMS error curve.

    A SINGLE run is one realisation. It wanders, and it may even drift back
    toward zero by luck -- comparing it against the analytic laws, which are
    ensemble predictions, is not a fair test. Averaging many independent
    runs is what makes the comparison meaningful.
    """
    fs = 1.0 / np.median(np.diff(t))
    n_cal = int(round(calib_seconds * fs))
    n_seg = int(round(seg_seconds * fs)) + n_cal     # run length AFTER calibration
    n_runs = len(t) // n_seg

    horiz = np.empty((n_runs, n_seg - n_cal))
    total = np.empty((n_runs, n_seg - n_cal))
    for i in range(n_runs):
        sl = slice(i * n_seg, (i + 1) * n_seg)
        tt, p = dead_reckon(t[sl], f[sl], w[sl], n_cal)
        horiz[i] = np.hypot(p[:, 0], p[:, 1])
        total[i] = np.linalg.norm(p, axis=1)
    return tt, horiz, total


# ==========================================================================
# analytic error-growth laws
# ==========================================================================
def coefficients_from_stage1():
    """Pull all four error coefficients from the Stage 1 Allan curves.

    Bias instability:  B = sigma_min / 0.6643,  0.6643 = sqrt(2 ln2 / pi).
    For the GYROSCOPE there is no interior minimum -- Android's runtime bias
    correction high-passes the drift away -- so the last point is used as an
    UPPER BOUND. Say that when quoting it.

    White-noise coefficients are fitted with the slope FIXED at -1/2 over the
    clean region and evaluated at tau = 1 s. Do not read the value at
    tau = 1 s directly: on this sensor tau = 1 s sits in the correlated-noise
    shoulder, and the direct read underestimates the gyro ARW by 2.4x.
    """
    g_tab = np.loadtxt(FIGDIR / "allan_gyro.csv", delimiter=",", skiprows=1)
    a_tab = np.loadtxt(FIGDIR / "allan_accel.csv", delimiter=",", skiprows=1)
    tau = g_tab[:, 0]

    def fixed_slope_fit(tab, lo, hi):
        sel = (tau >= lo) & (tau <= hi)
        return np.mean([np.exp(np.mean(np.log(tab[sel, a + 1])
                                       + 0.5 * np.log(tau[sel]))) for a in (0, 1)])

    return dict(
        B_accel=np.nanmin(a_tab[:, 1:3], axis=0).mean() / 0.6643,
        B_gyro=np.nanmin(g_tab[:, 1:3], axis=0).mean() / 0.6643,
        N_arw=fixed_slope_fit(g_tab, 30, 300),     # gyro clean -1/2 region
        K_vrw=fixed_slope_fit(a_tab, 0.3, 1.0),    # accel has no clean region
    )


def analytic(t, c, g=G_NOMINAL):
    """The four position-error growth laws, as RMS contributions.

    The two random-walk constants were derived and checked numerically:

      gyro ARW -> attitude is a random walk, dtheta_rms = N sqrt(t). The
      leaked horizontal acceleration is g*dtheta, and double-integrating a
      Brownian path gives Var = t^5/20 exactly, so the constant is
      1/sqrt(20) = 0.223607. A 4000-trial simulation returned 0.2248.

      accel VRW -> velocity is a random walk; integrating once gives the
      textbook 1/sqrt(3) = 0.5774. The same simulation returned 0.57546.

    Returns a dict so the caller can see which term dominates where -- which
    is the actual point of the exercise.
    """
    return {
        r"accel bias  $\frac{1}{2}bt^2$": 0.5 * c["B_accel"] * t ** 2,
        r"accel VRW  $Kt^{3/2}/\sqrt{3}$": c["K_vrw"] * t ** 1.5 / np.sqrt(3),
        r"gyro bias  $\frac{1}{6}g\epsilon t^3$": g * c["B_gyro"] * t ** 3 / 6.0,
        r"gyro ARW  $gNt^{5/2}/\sqrt{20}$": g * c["N_arw"] * t ** 2.5 / np.sqrt(20),
    }


# ==========================================================================
def plot_growth(tt, horiz, total, coeffs, outfile):
    rms_h = np.sqrt((horiz ** 2).mean(axis=0))
    rms_t = np.sqrt((total ** 2).mean(axis=0))
    lo = np.percentile(total, 16, axis=0)
    hi = np.percentile(total, 84, axis=0)

    terms = analytic(tt, coeffs)
    rss = np.sqrt(sum(v ** 2 for v in terms.values()))
    t_cross = 3 * coeffs["B_accel"] / (G_NOMINAL * coeffs["B_gyro"])

    fig, ax = plt.subplots(figsize=(8.6, 6.4))
    m = tt > 0
    ax.fill_between(tt[m], lo[m], hi[m], color="0.75", alpha=0.35, lw=0,
                    label="16-84th percentile across runs")
    ax.loglog(tt[m], rms_t[m], color="#111111", lw=2.2,
              label=f"measured RMS, {horiz.shape[0]} runs")
    ax.loglog(tt[m], rms_h[m], color="#555555", lw=1.2, ls="--",
              label="measured RMS, horizontal only")
    styles = [("#1f77b4", ":"), ("#9467bd", ":"), ("#d62728", "-."), ("#ff7f0e", "-.")]
    for (lab, val), (col, ls) in zip(terms.items(), styles):
        ax.loglog(tt[m], val[m], color=col, ls=ls, lw=1.3, label=lab)
    ax.loglog(tt[m], rss[m], color="#2ca02c", lw=1.8, label="RSS of the four")
    ax.axvline(t_cross, color="0.5", lw=0.9)

    ax.set_xlabel("time since end of alignment  $t$  [s]")
    ax.set_ylabel("position error  [m]")
    ax.set_title("Dead-reckoning error growth on a stationary phone\n"
                 "(true displacement is zero, so all of this is error)",
                 loc="left", fontsize=11, weight="bold")
    ax.grid(True, which="both", alpha=0.25, lw=0.5)
    ax.legend(frameon=False, fontsize=8, loc="upper left", ncol=1)
    fig.tight_layout()
    fig.savefig(outfile, dpi=150)
    print(f"wrote {outfile}")
    return rms_t, terms, rss, t_cross


def main():
    FIGDIR.mkdir(exist_ok=True)
    t, f, w = load_merged()
    print(f"merged: N={len(t)}  fs={1/np.median(np.diff(t)):.4f} Hz")

    c = coefficients_from_stage1()
    print(f"from Stage 1:")
    print(f"  B_accel = {c['B_accel']:.3e} m/s^2 = {c['B_accel']*1e5:.1f} mGal")
    print(f"  B_gyro  = {c['B_gyro']:.3e} rad/s = {np.degrees(c['B_gyro'])*3600:.3f} deg/h  (UPPER BOUND)")
    print(f"  N_arw   = {c['N_arw']:.3e} rad/sqrt(s) = {np.degrees(c['N_arw'])*60:.4f} deg/sqrt(h)")
    print(f"  K_vrw   = {c['K_vrw']:.3e} m/s^1.5")

    t0 = time.perf_counter()
    tt, horiz, total = ensemble(t, f, w)
    print(f"{horiz.shape[0]} runs of {SEGMENT_SECONDS:.0f} s in "
          f"{time.perf_counter()-t0:.1f} s")

    rms, terms, rss, t_cross = plot_growth(tt, horiz, total, c,
                                           FIGDIR / "dead_reckoning_growth.png")
    print(f"\n  bias crossover t = 3B_a/(g B_g) = {t_cross:.1f} s")
    keys = list(terms)
    short = ["a-bias", "a-VRW", "g-bias", "g-ARW"]
    print("   t(s)  measured  " + "  ".join(f"{s:>9s}" for s in short) + "        RSS")
    for tq in (1, 5, 10, 20, 30, 60):
        j = int(np.argmin(np.abs(tt - tq)))
        print(f"  {tq:4d}  {rms[j]:8.3f}  " +
              "  ".join(f"{terms[k][j]:9.4f}" for k in keys) + f"  {rss[j]:9.3f}")


if __name__ == "__main__":
    main()
