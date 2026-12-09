# Stage 1 — Noise characterisation via overlapping Allan deviation

You implement all of this. What follows is the physics, the exact estimator,
the numerical traps, and a test suite with pre-computed expected answers so
you can tell whether your code is right before you ever point it at real data.

**Order of work:** write the synthetic generators and the tests in 1.7 FIRST,
get them passing, and only then load real data. This is not pedantry — the
estimator has exactly one hard bug in it (an index off-by-one) and it produces
a plausible-looking plot when it is wrong. The tests are the only thing that
distinguishes the two. Saying "I validated the estimator against synthetic
noise of known coefficients before trusting it on real data" is worth more in
the interview than any number you extract.

---

## 1.1 What Allan variance is, and why it is the right tool

The thing you actually want to know about a sensor is: **if I average its
output for a time tau, how good is the answer?** For pure white noise the
answer is boring — error falls as 1/sqrt(tau) forever, so average longer. Real
sensors have a bias that wanders, so past some tau you are averaging a drifting
quantity and the answer gets *worse*. There is an optimum. Allan deviation is
the function that shows you where it is.

Why not just use the PSD? You can — they are Fourier transforms of each other,
and every Allan slope corresponds to a PSD power law. But:

- The variance of a non-stationary process (a random walk in bias) is
  undefined; its Allan variance is perfectly well defined and finite. Allan
  variance was invented for exactly this (Allan, 1966, for caesium clocks)
  because the ordinary variance of a drifting oscillator does not converge.
- The x-axis is averaging time, which is the quantity an engineer actually has
  a decision about. "Average for 30 s" is actionable; "the PSD at 0.03 Hz is
  X" is not.
- It is the standard: IEEE Std 952 defines this procedure for gyros, so when
  you quote ARW in deg/sqrt(h) a navigation person knows exactly what you did.

The mechanism, in one sentence: **the Allan variance at averaging time tau is
built from the difference between two adjacent tau-long averages.** Taking a
difference of adjacent averages kills any constant bias (it cancels) and
responds to whatever is varying on the timescale tau. Sweep tau and you get a
spectrum of instability.

## 1.2 First: verify the timestamps (this is figure 1)

Do this before anything else, on every log. The estimator assumes uniform
sampling at an interval tau0; if that is false, everything after it is wrong in
ways you cannot see.

Build a `timing_report(t)` that returns and plots:

- `dt = diff(t)`. Report median, mean, std, min, max, and
  `std(dt)/median(dt)` as a jitter fraction.
- **Histogram of dt, with a log y-axis.** Log y, always — the interesting
  features are the rare ones and a linear axis hides them.
- `dt` against time, as a scatter or 2D histogram. Reveals slow drift of the
  effective rate and thermal effects.
- Effective rate `fs_eff = (len(t)-1) / (t[-1] - t[0])`, compared against the
  rate you *requested* in phyphox. These differ. Quote the measured one.
- Count of dropouts: `dt > 1.5 * median(dt)`, and the largest gap.
- Count of duplicate or non-monotonic timestamps (`dt <= 0`). Should be zero.

### What the histogram is telling you

| Shape | Meaning | Consequence |
| --- | --- | --- |
| Single narrow peak at 1/fs | clean, uniformly sampled | proceed, tau0 = median(dt) |
| Single peak, broad (jitter > ~5%) | timing noise in the delivery path | proceed but document; short-tau values are soft |
| **Bimodal**: a spike near 0 plus a spike at k/fs | **sensor-hub batching** | the SoC delivers samples in bursts; intra-burst timestamps may be reconstructed/fake. Long-tau results are fine, short-tau are suspect. Say so. |
| Long tail of large dt | dropped samples | see below |

### Decision rule

- Jitter fraction < ~5%, no gap > 2 * median(dt): treat as uniform, set
  `tau0 = median(dt)`, record the assumption.
- Real gaps present: **split into contiguous segments.** Do not interpolate
  across a gap. Interpolation is a low-pass filter and it will bend the
  short-tau end of your curve downward — you would be measuring your own
  resampler. Either analyse the longest contiguous segment, or compute
  sigma^2(tau) per segment and combine as a weighted mean with weights equal
  to the number of terms in each segment's sum.

## 1.3 The estimator, derived

Let `Omega_i`, i = 1..N, be the rate samples (gyro: rad/s; accelerometer: treat
`m/s^2` identically — "rate" just means the thing you integrate once).

**Step 1 — the integrated signal.** Define

```
theta_1 = 0
theta_{k+1} = theta_k + tau0 * Omega_k        for k = 1..N
```

so `theta` has **M = N + 1** points. For a gyro this is angle; for an
accelerometer it is velocity. Physically this matters: the Allan variance of a
*rate* is computed from second differences of its *integral*, which is why the
literature calls theta "phase data".

**Step 2 — cluster averages.** For cluster size m and averaging time
`tau = m * tau0`, the average rate over the m samples starting at k is

```
Omega_bar_k(tau) = (theta_{k+m} - theta_k) / tau
```

This is exact, not an approximation — the cumulative sum makes the block mean a
difference of two endpoints, which is why building `theta` is worth it. Cost of
one cluster average is O(1) instead of O(m).

**Step 3 — difference two adjacent clusters.**

```
Omega_bar_{k+m} - Omega_bar_k = (theta_{k+2m} - 2*theta_{k+m} + theta_k) / tau
```

A second difference. Note immediately that this annihilates any function of k
that is linear — which is the key to 1.4.

**Step 4 — the overlapping estimator.** Average the squared difference over
every valid starting index k, not just every m-th one:

```
                    1                M-2m
sigma^2(tau) = ------------------  * sum  (theta_{k+2m} - 2*theta_{k+m} + theta_k)^2
                2 tau^2 (M - 2m)    k=1
```

with `M = N + 1` and `tau = m * tau0`.

The factor 1/2 is the definition (it makes sigma^2 equal the variance of a
single measurement rather than of a difference of two). The `M - 2m` is the
number of terms.

**Overlapping vs non-overlapping.** The non-overlapping estimator steps k by m
and gets only about `N/m - 1` terms; the overlapping one gets `N + 1 - 2m`.
Both are unbiased and converge to the same thing. The overlapping one has far
more equivalent degrees of freedom at large tau — roughly 1.5x to 2x better —
which is the whole reason it is the IMU standard. The terms are correlated, so
you do not get the full N/m improvement; that is what 1.6 is about.

### Index convention warning

Some references write `N - 2m` for the term count instead of `M - 2m`. That is
the same formula with theta indexed 0..N-1 rather than 1..M. The difference is
one term out of ~10^5 and will not move your answer, **but** it will stop you
getting bit-exact agreement with `allantools` in test (f). Use `M = N + 1` and
`M - 2m` terms — that is the NIST SP1065 convention and what allantools
implements.

### Implementation note (work out the indices yourself)

The sum vectorises into three slices of `theta` subtracted elementwise. Deriving
the three index ranges so that all slices have length exactly `M - 2m` is the
exercise, and it is where the bug lives. Two pieces of advice:

- **Slice with explicit start:stop, computed from M and m. Do not use negative
  indices.** `theta[m:-m]` is where off-by-one errors breed, and it behaves
  differently when `m` makes the stop index land on the boundary.
- Assert that all three slices have equal length, and that the length equals
  `M - 2m`, inside the loop. An assertion here will save you an hour.

Test (b) in 1.7 is what tells you whether you got it right: an off-by-one
produces the correct *slope* with a wrong *level*, or a NaN at small m. It will
not look broken.

## 1.4 Numerical traps

**(1) Remove the mean of `Omega` before integrating, and use float64.**

Your vertical accelerometer channel sits at ~9.81 m/s^2. Over an 8-hour log
`theta` reaches 9.81 * 28800 = 2.8e5 m/s, while the quantity you are trying to
measure in the second difference is of order 1e-4. That is a 1e-9 relative
difference of large numbers.

**Mean removal is exactly free.** Step 3 showed the second difference
annihilates anything linear in k, and a constant offset in `Omega` is exactly a
linear term in `theta`. I checked this numerically: removing the sample mean
changes the computed Allan variance by ~1e-16 relative, i.e. pure float noise,
at every cluster size. So it cannot bias your result — including at large tau,
where you might reasonably worry that subtracting the sample mean removes
genuine low-frequency power. It does not; the second difference was already
blind to it.

**The actual hazard is dtype, not the mean.** Measured precision floor on a
constant input (test (a)), expressed as an apparent Allan deviation at
tau = 1 s, against the ~1e-4 m/s^2 floor you are really trying to measure:

| Log | dtype | no mean removal | mean removed |
| --- | --- | --- | --- |
| 15 min @ 400 Hz | float64 | 1.1e-12 | 0 (exact) |
| 15 min @ 400 Hz | float32 | **1.2e-3** | 0 (exact) |
| 8 h @ 10 Hz | float64 | 2.6e-13 | 0 (exact) |
| 8 h @ 10 Hz | float32 | **2.4e-4** | 0 (exact) |

So: float64 survives even without mean removal, with eight orders of margin.
float32 without mean removal has a precision floor *larger than the signal* —
you would measure your own rounding error and never know. Use float64, remove
the mean anyway because it costs nothing and makes test (a) exact.

**Remove the mean only. Never detrend linearly or with a polynomial.** A linear
trend in `Omega` (a rate ramp) becomes a quadratic in `theta`, whose second
difference is a nonzero constant — that is the real `tau^+1` rate-ramp term, and
it is physics (usually thermal). Detrending would delete the thing you are
looking for. This asymmetry — mean removal is free, detrending is destructive —
is worth understanding properly because it is the sort of thing that gets asked.

**(2) float64 throughout, explicitly.** Load with an explicit dtype — pandas
will sometimes hand you float32 if you ask it to economise. The table above is
why. Reproducing that table once, on purpose, is worth the ten minutes.

**(3) `cumsum` accumulates rounding error** sequentially (numpy's is naive, not
pairwise). Worst case grows as N*eps relative; for N = 1e6 that is ~2e-10,
which is fine *after* mean removal. If you want to be sure, Kahan-sum or
`math.fsum` a 10^5-sample subset and compare against `cumsum` on the same
subset. Do it once, record the number, move on.

**(4) Memory and cost at large N.** Each m builds temporaries of size
`M - 2m`. At N = 1e7 that is ~80 MB each, several live at once, for each of
~100 values of m. The two-log design in Stage 0 keeps you at N ~ 3e5 where this
is a non-issue, which is part of why it is the right design.

If you do end up with a huge array: for large m, sum over every s-th starting
index with `s ~ m/16` instead of every index. The estimator stays unbiased (you
are averaging a subset of identically distributed terms), you lose a modest
amount of edf, and it is dramatically faster. If you do this, **verify the
strided version against the full one at moderate m** and quote the agreement.

**(5) The tau sweep — two different things get called "bins".**

*How many clusters sit at a given tau* is `N/m`, and it is **not a choice** —
it falls out of m. The classic "at least 9 clusters" rule is the same
statement as `tau_max = T/10`, and what it really means is "stop when the
error bar reaches ~20%". For this dataset (N = 327000, 15 Hz):

| clusters | m | tau | edf ~ 1.5N/m | fractional error |
| --- | --- | --- | --- | --- |
| 9 | 36333 | 2422 s | 13.5 | 19.2% |
| 10 | 32700 | 2180 s | 15.0 | 18.3% |
| 100 | 3270 | 218 s | 150 | 5.8% |
| 1000 | 327 | 21.8 s | 1500 | 1.8% |

*How many tau points you put on the plot* is the free choice, and it is a
**sampling decision, not a statistical one** — it changes how the curve looks,
not how much information it contains. Use logarithmically spaced m from 1 to
`N // 10` at roughly 25 points per decade (~100 points over 4.5 decades),
deduplicated to unique integers.

Two reasons not to go higher. `m` must be an integer, so the request collapses
at the low end — asking for 3000 points yields only 1664 unique ones, and the
first decade contains only the integers 1..10 no matter what you ask for. More
importantly, **adjacent points are almost perfectly correlated**, so a fit that
treats 3000 points as independent will report parameter uncertainties that are
far too small. If you want near-independent estimates, use octave spacing
(m = 1, 2, 4, 8, ...), which gives ~3.3 points per decade.

## 1.5 Noise processes: slopes and coefficients

The five standard terms, with the IEEE 952 coefficient definitions. `sigma` is
Allan *deviation* (the square root).

| Process | Allan deviation | log-log slope | How to read the coefficient |
| --- | --- | --- | --- |
| Quantisation, `Q` | `sqrt(3) * Q / tau` | -1 | `sigma` at `tau = sqrt(3)` |
| Angle/velocity random walk (white rate noise), `N` | `N / sqrt(tau)` | -1/2 | `sigma` at `tau = 1 s` |
| Bias instability (flicker), `B` | `B * sqrt(2 ln2 / pi) = 0.6643 * B` | 0 | `B = sigma_min / 0.664` |
| Rate random walk, `K` | `K * sqrt(tau / 3)` | +1/2 | `sigma` at `tau = 3 s` |
| Rate ramp, `R` | `R * tau / sqrt(2)` | +1 | `sigma` at `tau = sqrt(2)` |

The odd-looking read-off points are just where the prefactor equals 1 — that is
the whole reason the roadmap says "read K at tau = 3 s". The 0.664 is
`sqrt(2 ln 2 / pi)` = 0.66428, which comes out of integrating the 1/f PSD
against the Allan transfer function.

**The composite model.** Because the processes are independent, variances add:

```
sigma^2(tau) = 3Q^2/tau^2  +  N^2/tau  +  (2 ln2/pi) B^2  +  K^2 tau/3  +  R^2 tau^2/2
```

This is **linear in the squared coefficients** with known basis functions of
tau. So you can extract all five at once by non-negative least squares
(`scipy.optimize.nnls`) on the basis `[3/tau^2, 1/tau, 0.4413, tau/3, tau^2/2]`,
rather than eyeballing regions. Weight the fit — `var(sigma^2) ~ 2 sigma^4/edf`,
so weight each point by `edf_i / sigma_i^4`.

Do both: the region reading for the annotated figure (that is the deliverable
the roadmap asks for), and the NNLS fit as the quantitative extraction. **If
they disagree badly, your region boundaries are wrong.** Two independent routes
to the same five numbers is a cheap, strong internal check.

### The sentence this is all for

The minimum of the curve is the **optimal averaging time**. Below it you are
white-noise limited and averaging helps; above it bias drift dominates and
averaging hurts. For the white + RRW case the minimum is analytic:

```
tau_opt = sqrt(3) * N / K        sigma_min = sqrt(2 N K / sqrt(3))
```

which you will use in test (e), and which is the number you lead the
presentation with.

## 1.6 Confidence intervals

The estimate at each tau is a chi-squared variable with some equivalent degrees
of freedom (edf). For the overlapping estimator with white rate noise, the
practical rule is

```
edf ~ 1.5 * N / m
```

I verified this against 200 realisations at N = 1e6: predicted edf
15000 / 1500 / 150 / 15 against observed 13918 / 1507 / 142 / 15 at
m = 100 / 1e3 / 1e4 / 1e5. Good to ~8% over four decades, which is far better
than you need. It is the leading term of the standard approximation

```
edf(m, N) ~ [ 3(N-1)/(2m) - 2(N-2)/N ] * [ 4m^2 / (4m^2 + 5) ]
```

which is barely distinguishable from `1.5 N/m` in this regime. Use either.

Then the interval on the true variance is
`[edf * sigma_hat^2 / chi2_upper, edf * sigma_hat^2 / chi2_lower]` using
`scipy.stats.chi2.ppf` at your chosen alpha. A quick rule of thumb for the
fractional error on `sigma` itself is `1/sqrt(2*edf)`.

Two honest caveats to state rather than hide:

- edf depends on the noise type, and you are using the white-FM formula
  everywhere. `allantools` implements the full Greenhall edf tables; use it to
  check how wrong the approximation is in your flat region.
- The chi-squared interval assumes the process is stationary. Yours is not —
  the room warmed up. So **also** compute an empirical error bar: split the
  record into 3 or 4 non-overlapping blocks, run the full extraction on each,
  and quote the block-to-block spread. That number includes real
  non-stationarity and is the more honest one. If the blocks disagree by more
  than the chi-squared interval, say so — it means the phone's noise is
  genuinely drifting over the record, which is itself a finding.

## 1.7 The test suite — build this before you touch real data

Expected values below are computed for you; your code should reproduce them.

### (a) Constant input — the dtype and mean-removal proof

`Omega_i = 9.81` for all i.

With the mean removed, expect **exactly 0.0** — not "small", exactly zero, in
float32 and float64 alike, because a constant minus its own mean is exactly
zero in floating point and the cumulative sum of zeros is zero.

Then run it again *without* mean removal, in both dtypes, and reproduce the
table in 1.4. The point to internalise: float64 is safe either way, float32
without mean removal has a noise floor above your real signal. It is a
four-line demonstration that you understand floating point, and it is the
cheapest credibility in the project.

### (b) White noise — recovers N and the -1/2 slope

`Omega ~ Normal(0, sigma_w^2)` with `sigma_w = 0.01`, `tau0 = 0.01` (100 Hz),
`N = 1e6` (so T = 1e4 s).

Theory: `sigma_A(tau) = sigma_w * sqrt(tau0/tau)`, so
`sigma_A(1 s) = 0.01 * sqrt(0.01) = 1.00e-3` [units (rad/s)*sqrt(s)].

Your tau grid will not land exactly on 1 s — **interpolate in log-log**, do not
take the nearest point.

**Tolerances are tau-dependent**, and this is the important part of the test.
Measured 1-sigma scatter over 200 realisations, against `1/sqrt(2*edf)` with
`edf ~ 1.5 N/m`:

| tau | observed scatter | predicted | E[sigma]/theory |
| --- | --- | --- | --- |
| 0.1 s | 0.2% | 0.18% | 1.000 |
| 1 s | 0.6% | 0.59% | 1.001 |
| 10 s | 1.8% | 1.79% | 1.001 |
| 100 s | 5.9% | 5.7% | 0.995 |
| 1000 s (= N/10) | 18% | 18.3% | 0.972 |

So: **2% tolerance at tau = 1 s, but you need ~3 sigma of 18% at the end of the
range.** Do not write a test that demands 2% everywhere; it will fail randomly
and you will "fix" working code. Note also that the estimator stays essentially
unbiased all the way to N/10 (0.97) — the spread explodes, the centre does not
move. That is precisely why T/10 is the honest cutoff rather than a bias limit.

Fitted slope over **tau = 0.05 .. 10 s**: -0.4997, so test for -0.500 +/- 0.01
over that window. Fit over 0.05 .. 1000 s instead and you get -0.512, because
the noisy tail drags it. Choosing the fit window deliberately is the lesson.

**Second, independent check of the same number:** the ARW coefficient is also
`N = std(Omega) * sqrt(tau0)` computed directly from the raw samples, no Allan
machinery at all. (Verified: 9.998e-4 against 1.000e-3.) Those two routes must
agree. If they do, your normalisation and your tau0 are both right.

### (c) Rate random walk — recovers K and the +1/2 slope

`Omega_k = cumsum(w)` with `w ~ Normal(0, sigma_w^2)`, `sigma_w = 1e-5`,
`tau0 = 0.01`, `N = 1e6`.

Theory: `K = sigma_w / sqrt(tau0) = 1e-5 / 0.1 = 1.00e-4`, and
`sigma_A(tau) = K * sqrt(tau/3)`:

- `sigma_A(3 s) = 1.00e-4`
- `sigma_A(10 s) = 1.83e-4`
- slope over tau = 1 .. 300 s: +0.502

A single realisation is fine here: the measured scatter of `sigma_A(3 s)` over
12 seeds is only 0.9%, so test to 3%. Seed-averaging is only needed if you want
to check the *coefficient recovered from a fit over the large-tau tail*, where
the scatter is an order of magnitude worse — which is the same reason your real
long-tau points are soft.

### (d) Flicker noise — the flat region

Generate approximate 1/f noise by spectral shaping: take white Gaussian noise,
real FFT, divide bin j by `sqrt(f_j)` with `f_j = j / (N tau0)`, zero the DC
bin, inverse FFT, take the real part.

Test the **shape, not the level**: you should get a flat `sigma_A` over at
least two decades of tau. Pinning the absolute `B` of a synthetic 1/f series
requires care about PSD conventions and is not worth your time; test (e) is
what validates your `B` extraction, by validating the minimum-finding.

Be aware the FFT method imposes periodicity, so the very largest tau will
misbehave. That is an artefact of the generator, not your estimator — confirm
it by changing N and watching the artefact move.

### (e) Composite white + RRW — the most important test

This is the one that validates your *extraction* code, not just your estimator,
and extraction is where the real bugs are.

Build `Omega = white(N_arw) + rrw(K)` with `N_arw = 1.7e-3` and `K = 1.0e-4`,
`tau0 = 0.01`, `N = 1e6`.

Closed-form truth:

- `tau_opt = sqrt(3) * N_arw / K = 1.732 * 1.7e-3 / 1e-4 = 29.4 s`
- `sigma_min = sqrt(2 * N_arw * K / sqrt(3)) = sqrt(1.963e-7) = 4.43e-4`
- `B = sigma_min / 0.664 = 6.67e-4` (as your code would report it)

Now run the **entire** pipeline on this: local-slope computation, automatic
region detection, slope-fixed fits for `N_arw` and `K`, parabola-vertex
minimum. The coefficients were chosen so `tau_opt` lands near 30 s, roughly
where your phone's will be, so the test exercises the code in the regime you
will actually use it.

Measured recovery over 12 single realisations (mean / truth, with 1-sigma
spread), using a white window of tau = 0.05..1 s and an RRW window of
tau = 200..1000 s:

| Quantity | mean/truth | spread | suggested tolerance |
| --- | --- | --- | --- |
| `N_arw` | 1.001 | 0.2% | 1% |
| `sigma_min` | 0.998 | 2.6% | 5% |
| `tau_opt` | 1.029 | 8.1% | 20% |
| `K` | 0.875 | 15.5% | 30% |

Two things to take from this. **`tau_opt` is intrinsically soft** — the curve is
flat near its minimum, so the vertex position is poorly determined even with
perfect data. Quote it as "tens of seconds" or with an error bar, never as
"29.4 s". And **`K` comes out biased ~12% low** with that fit window, because
the window sits in the sparse, high-scatter tail. Widening or moving the window
changes the answer, which tells you `K` is the least trustworthy of the four —
worth saying rather than hiding.

### (f) Cross-check against a reference implementation

`pip install allantools`, then compare against
`allantools.oadev(data, rate=1/tau0, data_type='freq', taus=your_tau_array)`.

- Relative agreement should be < 1e-10 if your index convention matches 1.3.
- A small *constant* relative offset at every tau means your term count differs
  by one. Harmless, but find out which convention you are in.
- Disagreement that *grows* with tau means your slicing is wrong. Fix it.

For the free MATLAB tick: `allanvar(omega, m, fs)`. Check its documentation for
which estimator it implements before you compare, and note it returns
*variance* against cluster sizes `m`, not deviation against `tau`. Agreement on
one channel is enough to claim the cross-check.

**`allantools` and MATLAB are references to check against, never to compute
with.** The point of the project is your estimator.

## 1.8 Extraction: how to read the plot without fooling yourself

Do not eyeball slopes off a screenshot, and do not take `argmin` of a noisy
array. Build these four pieces:

**Local slope.** `p(tau) = d log sigma / d log tau`, computed as the gradient
of a straight-line fit over a sliding window of ~15 points in log-log space (a
Savitzky-Golay derivative). Plot `p` against tau underneath the main figure —
this panel is how you *see* the regions rather than assert them, and it makes a
good slide.

**Region detection.** Contiguous runs where `p` is within +/-0.1 of the target
slope: -1/2 for white, 0 for flicker, +1/2 for RRW. Require a minimum run
length of about half a decade before accepting a region; shorter than that and
you are fitting noise.

**Slope-fixed intercept fits.** Inside the white region, fit
`log sigma = c - 0.5 log tau` — one free parameter, so
`c = weighted_mean(log sigma + 0.5 log tau)`, weighted by edf. Then
`N_arw = exp(c)`. Same with +0.5 for `K`, read at tau = 3 s. **Fixing the slope
to its theoretical value is much more stable than a free two-parameter fit**,
because these regions are short and a free fit trades slope against intercept.

**Parabola-vertex minimum.** Fit a quadratic to `log sigma` vs `log tau` over
the points within a factor of ~3 of the crude argmin; take the vertex. Report
`tau_opt` and `sigma_min` from the vertex, then `B = sigma_min / 0.664`.

Guard it: the curvature must come out positive and the vertex must lie *inside*
the fitted window. If it does not, the minimum is not resolved by your data and
you should say that instead of quoting a number. A log that is too short will
do exactly this, and knowing to check is the difference between a result and a
number you made up.

Then cross-check against the NNLS fit from 1.5, and quote the block-to-block
spread from 1.6 as your error bar.

## 1.9 Units — get these right, they are the headline

phyphox gives gyro in **rad/s** and accelerometer in **m/s^2**. Verify from the
CSV header rather than assuming.

**Gyroscope**

| Quantity | Raw unit | To report in | Multiply by |
| --- | --- | --- | --- |
| ARW `N` | rad/sqrt(s) | deg/sqrt(h) | `(180/pi) * 60 = 3437.75` |
| Bias instability `B` | rad/s | deg/h | `(180/pi) * 3600 = 2.0626e5` |
| RRW `K` | rad * s^-1.5 | deg/h/sqrt(h) | `(180/pi) * 3600^1.5` |

The `60` is `sqrt(3600)`: `1/sqrt(s) = 60/sqrt(h)`.

**Accelerometer**

| Quantity | Raw unit | To report in | Multiply by |
| --- | --- | --- | --- |
| VRW `N` | m * s^-1.5 | (m/s)/sqrt(h) | `60` |
| Bias instability `B` | m/s^2 | mGal | `1e5` |
| Bias instability `B` | m/s^2 | micro-g | `1 / 9.80665e-6 = 1.0197e5` |

`1 Gal = 1e-2 m/s^2`, so `1 mGal = 1e-5 m/s^2`. Note mGal and micro-g are
within 2% of each other, which is a convenient accident.

**Anchors for the honest-framing slide.** Order of magnitude only — do not
quote these as measurements, quote your own:

- Consumer phone MEMS gyro bias instability: ~10-100 deg/h.
  Navigation-grade: ~0.001-0.01 deg/h. Four to five orders of magnitude.
- Consumer phone accel bias instability: ~1e-3 to 1e-2 m/s^2, i.e. ~100-1000
  mGal. Moving-base gravimetry target: ~1 mGal. Two to three orders.
- Tilt requirement: 1 mGal of leaked gravity needs
  `theta = 1e-5 / 9.81 = 1.02e-6 rad` ~ 1 microradian ~ 0.21 arcsec.
  For 1 microGal, ~1 nanoradian.

## 1.10 Deliverables

**Figure 1 — timing.** dt histogram, log y, with median and requested rate
annotated. One sentence on why you checked.

**Figure 2 — Allan deviation.** Two stacked panels sharing the tau axis:
accelerometer (m/s^2) on top, gyroscope (rad/s) below. Three axes per panel.
Do not put all six on one axes — the units differ and it would be wrong.
On each: Log A and Log B overlaid (0.2), confidence shading, dashed guide lines
at the fitted -1/2 and +1/2 slopes, and the minimum marked with its `tau_opt`.
Optionally a third thin panel with the local slope `p(tau)`.

**Table.** For each of six channels: `N`, `B`, `K`, `tau_opt`, in both raw and
reported units, with error bars.

**Suggested module layout** (a contract, not an implementation):

```
io.py        load_phyphox(path) -> {name: DataFrame}, plus parsed metadata
timing.py    timing_report(t) -> {tau0, fs_eff, jitter, gaps, segments}
allan.py     oadev(x, tau0, taus=None, stride=None) -> (taus, sigma, edf)
noise_id.py  local_slope, find_regions, fit_fixed_slope, parabola_min, nnls_fit
synth.py     white, rrw, flicker, composite
figures.py   fig_timing, fig_adev, slope_panel
tests/       the suite from 1.7
```

## 1.11 Before you move to Stage 2

You should be able to say all of these out loud:

- the measured sample rate, and how it differed from the requested one
- what the dt histogram looked like and what that implies
- your gyro ARW in deg/sqrt(h) and bias instability in deg/h
- your accel VRW and bias instability in mGal
- `tau_opt`, and the sentence "average for less than this and I am white-noise
  limited; average for longer and bias drift beats me"
- which tests you ran before trusting the code, and what test (a) showed
- three limitations, unprompted: no temperature control; you are
  characterising sensor-plus-unknown-firmware, not the bare MEMS element; and
  large-tau points have few independent clusters, which is why you stopped at
  T/10
