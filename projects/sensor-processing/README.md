# Characterising a phone IMU, and showing why attitude error is the binding constraint

Soham Bhar

**[Method note: Allan deviation](report/method-allan-deviation.md)**

A consumer MEMS IMU is characterised with the overlapping Allan deviation, and
the measured coefficients are then propagated through a strapdown
dead-reckoning pipeline to show, quantitatively, which error source dominates
at which timescale.

**Lead with this:** my phone's gyroscope has an angle random walk of
**0.49 deg/√h** and a bias instability below **1.7 deg/h**, and with those
numbers dead reckoning accumulates **26 m of position error in 60 seconds** —
dominated not by bias but by the random walk in attitude, because a tilt of
θ leaks g·θ of gravity into the horizontal channel.

---

## 1. Setup

| | |
| --- | --- |
| Device | OnePlus CPH2691, Android 16 |
| IMU | TDK-InvenSense **ICM-456xx** (accel + gyro, one package) |
| Logger | phyphox, accelerometer (with g) + gyroscope, one experiment |
| Recorded | 2026-10-25, 01:44 → 08:30 (+08:00), stationary, airplane mode, plugged in |
| Raw | 6.76 h, 365 046 samples/sensor, **15.00 Hz measured** |
| Analysed | t ∈ [60, 24330] s → 364 050 samples, τ_max = T/9 = **2697 s** |

Rate was chosen deliberately: phyphox buffers in RAM and the developers warn
it is unsuited to long runs, so 15 Hz for 6.7 h was traded against 400 Hz for
minutes. Allan deviation is a function of averaging time, not sampling rate —
the rate only sets how *short* a τ is reachable.

Measured |f| = 9.74848 m/s² against 9.7807 for Singapore: a ~0.33 % scale
error. Irrelevant to Allan variance, which sees only fluctuations, but it is
subtracted explicitly in Stage 2.

## 2. Stage 1 — noise characterisation

Overlapping Allan deviation, 99 log-spaced segment lengths, m = 1 … 40 450.

### Gyroscope

| channel | ARW [deg/√h] | bias instability [deg/h] | τ_opt |
| --- | --- | --- | --- |
| x | **0.486** ± 11 % | < 1.65 | not resolved |
| y | 0.657 ± 7 % | < 2.23 | not resolved |
| z | 0.885 | < 0.92 | not resolved |

### Accelerometer

| channel | bias instability [mGal] | τ_opt | VRW |
| --- | --- | --- | --- |
| x | **46.1** ± 25 % | 605 s | not determined |
| y | 69.6 ± 9 % | 11 s | not determined |
| z | < 180.3 | not resolved | not determined |

Uncertainties are the spread across four non-overlapping blocks of the record,
which includes real non-stationarity rather than assuming the process is
stationary. Entries marked "not determined" are exactly that — no region of
the required slope was found, so no number is quoted.

## 3. Stage 2 — dead reckoning

269 independent 60 s runs, each preceded by a 30 s static alignment
(initial attitude from gravity, gyro bias from the window mean). Attitude is
propagated by composing one quaternion per timestep; specific force is rotated
into the navigation frame and gravity subtracted before double integration.

Error budget at t = 60 s, using the Stage 1 coefficients:

| term | contribution |
| --- | --- |
| gyro ARW, g·N·t^2.5/√20 | **10.16 m** |
| gyro bias, g·ε·t³/6 | 3.31 m |
| accel bias, b·t²/2 | 1.03 m |
| accel VRW, K·t^1.5/√3 | 0.20 m |
| RSS of the four | 10.74 m |
| **measured RMS** | **25.65 m** |

Bias crossover at **t = 18.5 s**: below it the accelerometer dominates, above
it the gyroscope does, and it keeps winning because t³ beats t².

## 4. Findings

**The gyroscope has no bias-instability floor.** All three axes are still
falling at τ = 2697 s. The gyro means are 0.45–2.0 deg/h, against ~2000 deg/h
for an uncalibrated consumer MEMS part — Android's runtime bias correction is
active, and a bias estimator is a high-pass filter, so it removes exactly the
drift that would make the curve turn up. Only upper bounds are quoted.
x and y are flattening by the end (slopes −0.16 and −0.06), so their minimum
is probably just beyond the measured range.

**τ = 1 s is not in the white-noise region, and the standard read-off fails.**
The clean τ^−1/2 band is at **30–300 s**. Reading σ at τ = 1 s gives
5.77e-5 rad/√s; fitting the clean band and extrapolating gives 1.385e-4 — a
**factor of 2.4**. Always fit the region, never read the point.

**The five-process IEEE model does not describe this sensor below ~10 s.**
Local slope there is ≈ −0.27, flatter than white noise, which is the signature
of correlated samples — consistent with sensor-hub filtering and with the 1212
duplicate timestamps in the log. An unrestricted NNLS fit is dragged 3.9×
off; restricted to τ > 10 s it reproduces the region fit. The disagreement
between the two extraction routes *is* the evidence.

**Dead reckoning is dominated by angle random walk, not bias.** Android
suppresses the bias but cannot suppress white noise, so the t^2.5 term wins.
This is specific to a calibrated consumer part and inverts the usual
expectation.

**The environment is visible in the data.** Accel x shows a 18.2-minute cycle
with a harmonic series (16×, 12.6×, 8.8× above baseline) — almost certainly
the room's air-conditioning thermostat, coupling in as tilt. It appears on the
horizontal axis and not the vertical, which is what a tilt would do.

**The gyroscope cannot detect Earth's rotation.** Earth rate is 7.29e-5 rad/s;
the gyro LSB is 1.33e-4 rad/s. Earth's rotation is **0.55 of one count**. A
navigation-grade gyro detects it easily — that is what gyrocompassing is.

## 5. Why this matters for moving-base gravimetry

An accelerometer measures specific force, f = a − g: one equation, two
unknowns. Recovering g requires knowing a independently, which is why
gravimetry needs GNSS, and why the IMU must be characterised statically rather
than in motion — on a moving platform sensor error and real motion are not
separable, which is the identifiability problem at the heart of the field.

Attitude error does not hurt directly. It hurts because a tilt θ leaks g·sinθ
≈ gθ into the horizontal channel:

| attitude error | leaked acceleration |
| --- | --- |
| 1 µrad | 0.98 mGal |
| 3.2e-4 rad (this gyro after 60 s) | 314 mGal |

Against a 1 mGal target. Three independent showstoppers for doing gravimetry
with this hardware, each one line of arithmetic:

- accel bias instability 46–180 mGal against a 1 mGal target — 2 orders short
- 1 mGal needs attitude to 1 µrad; this gyro reaches that in well under a second
- the Eötvös term at 10 m/s east is ~146 mGal, and correcting it to 1 mGal
  needs east velocity to 7 cm/s; phone GNSS gives ~1 m/s

## 6. Validation

| check | result |
| --- | --- |
| overlapping vs non-overlapping estimator | agree to 1.2 % median (1 s < τ < 200 s) |
| quaternion algebra vs `scipy.spatial.transform` | 2e-16 over 400 random rotations |
| gyro-ARW position constant derived and simulated | exact 1/√20 = 0.22361 vs 0.2248 measured |
| accel-VRW constant simulated | textbook 1/√3 = 0.5774 vs 0.57546 measured |
| trim window justified by block test | first block z = −0.09, −0.61, −0.61 vs other eight |
| edf ≈ 1.5N/m verified | 200 realisations, good to 8 % over four decades |

**Not yet done:** a synthetic test suite with known noise coefficients
(white, rate random walk, and a composite with closed-form τ_opt). The
estimator is cross-checked against an independent implementation but its
absolute scale has not been verified against a signal of known ARW. That is
the honest gap.

## 7. Limitations

- The record was not temperature controlled, and the HVAC cycle is measurable
  in the data.
- This characterises **the MEMS element plus Android's calibration pipeline**,
  not the bare sensor. phyphox exposes an uncalibrated magnetometer but not an
  uncalibrated gyroscope, so this cannot be bypassed.
- Only one sampling rate. Everything below τ ≈ 0.13 s is unresolved, and 15 Hz
  is blind above 7.5 Hz, so out-of-band vibration may be aliasing into the
  measurement band. A 15-minute 200 Hz log would settle both.
- Large-τ points have few independent clusters; fractional uncertainty reaches
  19 % at τ = T/9, which is why the sweep stops there.
- Accelerometer VRW is not determined — there is no clean τ^−1/2 region.
- Stage 2 assumes perfect bias removal at alignment. With a 30 s window the
  bias estimate has uncertainty 8.1e-6 rad/s, comparable to the sensor's own
  bias instability, so part of the measured drift is the alignment procedure.

## 8. Repository

```
data.xlsx                         raw phyphox export (accel, gyro, metadata)
src/allan_plot.py                 Allan deviation; plain figure
src/extract.py                    coefficient extraction; annotated figure
src/dead_reckon.py                strapdown dead reckoning, ensemble, error growth
figures/allan_deviation.png       measured curves only, no fitted lines
figures/allan_deviation_fitted.png  same, with slope-fixed fits over detected bands
figures/dead_reckoning_growth.png   error growth vs the four analytic laws
figures/allan_{accel,gyro}.csv    tabulated sigma(tau)
notes/                            working notes, protocol, dataset triage
```

Reproduce with `python src/allan_plot.py`, then `src/extract.py`, then
`src/dead_reckon.py`. Requires numpy, scipy, pandas, matplotlib, openpyxl.

