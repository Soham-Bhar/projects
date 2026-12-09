"""Physical constants and literature values used throughout the analysis.

Sources
-------
h, e, c      : CODATA 2022 / SI definitions (exact since the 2019 SI redefinition).
               https://physics.nist.gov/cuu/Constants
R_inf        : CODATA 2022, 10973731.568157(12) m^-1.
d_NaCl       : (200) lattice plane spacing of NaCl, 282.01 pm (lab manual).
Mo Ka / Kb   : NIST X-ray Transition Energies Database (accessed 2026-10-18),
               https://physics.nist.gov/PhysRefData/XrayTrans/ ; underlying evaluation
               Deslattes et al., Rev. Mod. Phys. 75, 35 (2003). NOT the manual's 62.7 pm.
K-edge energies : Zr 17.998, Mo 19.999, Ag 25.514, In 27.940 keV.
"""

# --- exact SI constants ---
H_PLANCK = 6.62607015e-34      # J s   (exact)
E_CHARGE = 1.602176634e-19     # C     (exact)
C_LIGHT = 299792458.0          # m/s   (exact)

# hc/e expressed so that lambda[pm] = HC_OVER_E / U[kV]
HC_OVER_E = H_PLANCK * C_LIGHT / E_CHARGE * 1e9   # = 1239.842 pm kV

# --- crystal ---
D_NACL = 282.01                # pm, NaCl (200) plane spacing

# --- source lines ---
# NIST X-ray Transition Energies Database, direct-measurement column, accessed
# 2026-10-18 (https://physics.nist.gov/PhysRefData/XrayTrans/). The database is the
# Deslattes et al. evaluation, Rev. Mod. Phys. 75, 35 (2003).
#   KL3 (Ka1) = 0.70931715(41) A = 70.9317 pm
#   KL2 (Ka2) = 0.713607(12)   A = 71.3607 pm
#   KM3 (Kb1) = 0.632303(13)   A = 63.2303 pm
# The Ka1-Ka2 separation is 0.429 pm, well inside the 1.95 pm instrumental linewidth
# measured from the Ka peak, so the doublet is unresolved here and the 2:1
# intensity-weighted mean is the correct single value to use.
# Cross-check against the Mo K edge measured in Experiment 2:
#   E(Ka1) = E_K - E_L3 = 20.000 - 2.520 = 17.480 keV -> 70.93 pm
#   E(Kb1) = E_K - E_M3 = 20.000 - 0.392 = 19.608 keV -> 63.23 pm
# The lab manual quotes Kb ~ 62.7 pm, which is 0.8 % low and is not used here.
MO_KA1 = 70.9317               # pm
MO_KA2 = 71.3607               # pm
MO_KA = (2 * MO_KA1 + MO_KA2) / 3    # = 71.0747 pm, intensity-weighted
MO_KB = 63.2303                # pm, Kb1

# --- Moseley ---
R_INF = 1.0973731568e7         # m^-1

K_EDGE_KEV = {"Zr": 17.998, "Mo": 19.999, "Ag": 25.514, "In": 27.940}
Z_NUMBER = {"Zr": 40, "Mo": 42, "Ag": 47, "In": 49}
K_EDGE_PM = {el: HC_OVER_E / ev for el, ev in K_EDGE_KEV.items()}

# --- analysis settings (stated once, used everywhere) ---
N_BACKGROUND = 5        # points at the start of a scan averaged to give the background
ONSET_MIN_COUNTS = 50   # net counts a point must carry to count as real signal (~7 sigma)
ONSET_N_FIT = 5         # fallback if a voltage is missing from the table below

# Points fitted on the onset, chosen per voltage rather than fixed.
#
# The onset is a smooth curve and a straight line is a tangent approximation to it,
# so no number of points gives a statistically good fit (chi2/dof runs to several
# hundred at high voltage even with three points). The number of points is instead
# chosen from how lambda_min itself behaves as the fit is extended one point at a
# time. It rises while the fit is statistics-limited, peaks, then falls once
# curvature enters and the chord becomes shallower than the tangent. The peak is
# that crossover and is the most points that are genuinely linear.
#
# Where the peak is flat, the larger N is taken, so the fit uses as many points as
# the data supports. Values below are the peak of that curve at each voltage.
ONSET_N_FIT_BY_VOLTAGE = {
    18: 5, 20: 5, 22: 7, 24: 6, 26: 7,
    28: 6, 30: 5, 32: 5, 34: 6, 35: 6,
}
EDGE_N_SIDE = 3         # points averaged either side of a K edge to set its two levels

# Per-voltage override of the onset rule, keyed by tube voltage in kV.
#   n_bg          : points averaged for the background at that voltage
#   min_fit_lam   : the fit may not start below this wavelength / pm
#
# 28 kV is the only voltage that needs one. Its scan began at 4.0 deg with the
# onset at 4.50 deg, leaving just five pre-onset points, and the fifth (43.3 pm)
# already carries +2.05 net counts/s against neighbours scattering about zero.
# That point is in the bremsstrahlung toe and belongs in NEITHER window: counting
# it as background inflates b, and admitting it to the fit drags a curved point
# into a straight-line region. It is therefore excluded from both.
#
# 30 kV was checked and needs no override. Its background points read
# +0.98, -0.12, -0.32, -1.62, +1.08 with no trend, so the window is clean; its
# sensitivity comes only from the detection threshold falling between two points.
ONSET_OVERRIDE = {
    28: {"n_bg": 4, "min_fit_lam": 44.0},
}


def bragg_lambda(beta_deg, d=D_NACL, order=1):
    """Bragg's law: lambda = 2 d sin(beta) / n, with lambda and d in pm."""
    from math import radians, sin
    return 2.0 * d * sin(radians(beta_deg)) / order
