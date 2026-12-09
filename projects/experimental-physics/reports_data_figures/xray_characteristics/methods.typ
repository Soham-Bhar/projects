// ─────────────────────────────────────────────────────────────────────────────
//  Companion to REPORT.typ: how every uncertainty was obtained, and how the
//  point-selection and transmission analyses work.
//  Compile from the project root:   typst compile METHODS.typ
// ─────────────────────────────────────────────────────────────────────────────

#set document(title: "Methods and Error Trace", author: "Soham Bhar")

#set page(
  paper: "a4",
  margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
  numbering: "1",
)

#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true, leading: 0.72em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(M1)", supplement: "Equation")

#let C-tbl-header = luma(210)
#let C-tbl-stripe = luma(245)
#let C-code-bg    = rgb("#f6f8fa")

#show figure.caption: set text(size: 9.5pt)

#let tbl(cols, align: center + horizon, ..cells) = {
  set par(justify: false)
  table(
    columns: cols, stroke: 0.5pt, inset: 4.5pt, align: align,
    fill: (col, row) => if row == 0 { C-tbl-header }
                        else if calc.odd(row) { C-tbl-stripe } else { white },
    ..cells,
  )
}

#let hd(x) = text(weight: "bold")[#x]

// Algorithms and worked arithmetic are raw blocks so Typst does not parse the
// contents as markup ("<-" would otherwise be read as a label).
#show raw.where(block: true): it => block(
  width: 100%, fill: C-code-bg, inset: 8pt, radius: 3pt,
  stroke: 0.5pt + luma(190),
)[#set par(justify: false, leading: 0.62em)
  #text(font: "DejaVu Sans Mono", size: 8.5pt)[#it]]

#align(center)[
  #v(0.3em)
  #text(size: 20pt, weight: "bold")[Methods and Error Trace]
  #v(0.3em)
  #text(size: 13pt)[Companion to the report on X-Ray Characteristics and Interactions with Matter]
  #v(0.3em)
  #text(size: 12pt)[Soham Bhar #h(1em)]
  #v(0.6em)
  #line(length: 100%, stroke: 0.8pt)
]
#v(0.6em)

This document exists so that every uncertainty quoted in the report can be reproduced by hand. For
each one it gives the formula, the partial derivatives used to propagate it, and a fully worked
example with the actual intermediate numbers. It also sets out the two algorithms that are not
simple arithmetic: the point selection for the bremsstrahlung extrapolation and the transmission
analysis for the absorption edges.

Every number here is printed by `analysis/scripts/05_error_trace.py` into
`analysis/results/ERROR_TRACE.txt`, which carries the full output for all six reflections, all ten
voltages and all four foils rather than the single worked examples shown here.

#outline(indent: 1.2em, depth: 2)

#v(0.4em)

= What is treated as uncertain, and what is not

Uncertainties are instrumental and combine in quadrature. For $Q = f(x_1, x_2, dots)$ with
independent $x_i$,

$ (Delta Q)^2 = sum_i ((partial f) / (partial x_i))^2 (Delta x_i)^2 $ <eq:quad>

Two primary uncertainties enter the analysis (@tab:primary), and everything else is derived
from them through @eq:quad.

#figure(
  tbl((auto, auto, auto), align: left + horizon,
    hd[Quantity], hd[Primary uncertainty], hd[Where it is used],
    [Peak angle $beta$], [sample standard deviation of the refined peak angle over the repeat
      scans], [Experiment 1(i)],
    [Limit wavelength $lambda_min$], [fit error of the onset straight line, from
      $"var"(m)$, $"var"(c)$ and $"cov"(m,c)$], [Experiment 1(ii)],
    [Edge wavelength $lambda_K$], [sample standard deviation of the edge position over the repeat
      scans], [Experiment 2],
  ),
  caption: [The three primary uncertainties. Every quoted error descends from one of these.],
) <tab:primary>

@tab:excluded lists what is *not* propagated, with the reason in each case.

#figure(
  tbl((auto, auto), align: left + horizon,
    hd[Not propagated], hd[Reason],
    [$h$, $e$, $c$], [Exact by SI definition since 2019, so they contribute nothing.],
    [Tabulated $lambda_"lit"$ and $E_K$], [Taken as exact; their tabulated precision is far finer
      than anything measured here.],
    [Emission current $I$], [Sets only the number of counts. It cancels in an x-intercept and in a
      transmission ratio.],
    [Dwell time $Delta t$], [A setting, not a measurand. It changes the counting statistics, which
      are shown below to be negligible.],
    [Counting statistics], [Contribute $0.0013 degree$ to $0.0064 degree$ to the peak angles and
      $0.011$ to $0.017$ pm to the K edges, in both cases a small fraction of the repeat scatter
      actually observed.],
    [Goniometer zero offset], [Measured at $+0.0109 degree$ and reported as a result, but excluded
      from the error budget: it is a systematic with a known sign, not a random spread.],
    [Tube voltage $U$], [Taken as exact. Note that $lambda_min = A \/ U$ gives
      $Delta A \/ A = Delta U \/ U$, so this is the one omitted term that would enter $h$ directly.],
  ),
  caption: [Quantities deliberately left out of the budget.],
) <tab:excluded>

= Absolute and relative forms: which applies where

@eq:quad is dimensionally homogeneous as written, because each term
$(partial f \/ partial x_i) dot Delta x_i$ carries the units of $Q$ rather than those of $x_i$. The
partial derivative performs the unit conversion before the squaring. For the first reflection of
Experiment 1(i), for instance, $partial d \/ partial beta = -2494.7$ pm rad#super[-1], which
multiplied by $Delta beta = 9.618 times 10^(-5)$ rad gives $0.2399$ pm, a length.

For the special case of a pure product, quotient or power,

$ Q = k dot x_1^(alpha) x_2^(beta) dots
  quad arrow.r quad
  (Delta Q) / Q = sqrt( (alpha (Delta x_1) / x_1)^2 + (beta (Delta x_2) / x_2)^2 + dots ) $ <eq:relform>

the relative form @eq:relform is algebraically identical to @eq:quad and is simpler to apply. It is
used wherever it holds. It does not hold for sums, for weighted sums, for non-power functions such
as $sin beta$, or for correlated inputs, and @tab:forms records which form each step of the
analysis uses and why.

#figure(
  tbl((auto, auto, auto), align: left + horizon,
    hd[Step], hd[Form used], hd[Reason],
    [$h = A e \/ c$], [relative, @eq:relform], [Pure product; $e$ and $c$ exact, so
      $Delta h \/ h = Delta A \/ A$ exactly.],
    [$R = a^2$], [relative, @eq:relform], [Pure power: $Delta R \/ R = 2 Delta a \/ a$.],
    [$y = lambda_K^(-1 \/ 2)$], [relative, @eq:relform],
      [Pure power: $Delta y \/ y = 1/2 dot Delta lambda_K \/ lambda_K$.],
    [$d = n lambda \/ (2 sin beta)$], [relative, but $cot beta dot Delta beta$],
      [$d$ is not a power of $beta$. The fractional contribution is
       $cot beta dot Delta beta$, not $Delta beta \/ beta$. The two agree only at small angle,
       where $cot beta approx 1 \/ beta$; at $beta = 22.2 degree$ the shortcut is $5.3$ per cent
       wrong.],
    [Mean of the six $d$], [absolute], [Six measurements of one quantity in one unit. Both forms
      give $0.1055$ pm, so the distinction is empty here.],
    [$A = sum x y \/ sum x^2$], [absolute], [A weighted sum, not a product. Each term
      $x_i Delta y_i$ already has the units of $A$.],
    [$lambda_min = -c \/ m$], [absolute, with covariance],
      [A quotient, but $m$ and $c$ come from the same fit and are strongly anticorrelated.
       @eq:relform assumes independence and gives $3.77$ pm instead of $0.167$ pm, $23$ times too
       large.],
    [$sigma_K = - b \/ a$], [absolute, with covariance],
      [Same reason; ignoring the covariance inflates $Delta sigma_K$ by $8.6$ per cent.],
  ),
  caption: [Which form is used at each step. The relative form is used wherever it is exact; the
    absolute form is used where it is not.],
) <tab:forms>

The two entries carrying a covariance term deserve emphasis. For a ratio of two fitted parameters
the full expression is

$ ((Delta Q) / Q)^2 = ((Delta c) / c)^2 + ((Delta m) / m)^2
  - 2 ("cov"(m, c)) / (m c) $ <eq:ratiocov>

and the third term of @eq:ratiocov is not a correction but the dominant contribution: at $35$ kV it
cancels $99.8$ per cent of the first two. Dropping it would give
$h = (6.70 plus.minus 0.19) times 10^(-34)$ J s, which agrees with the defined value at
$0.4 sigma$ and would hide the systematic offset that the report identifies.

= Experiment 1(i): the lattice spacing

== Peak refinement

The counting rate is sampled every $0.1 degree$, so the true maximum of a reflection lies between
samples. A parabola through the peak point and its two neighbours gives the sub-step position,
@eq:parab:

$ beta_"peak" = beta_i + 1/2 dot (y_(-1) - y_(+1)) / (y_(-1) - 2 y_0 + y_(+1)) dot Delta beta $ <eq:parab>

where $y_(-1), y_0, y_(+1)$ are the three counting rates and $Delta beta = 0.1 degree$. This is
applied separately to each of the three survey scans, and $sigma(beta)$ is the sample standard
deviation (dividing by $n - 1$) of the three resulting angles.

== Propagation to the spacing

From Bragg's law with the order $n$ and the tabulated line wavelength,

$ d = (n lambda_"lit") / (2 sin beta)
  quad arrow.r quad
  (partial d) / (partial beta) = - (n lambda_"lit" cos beta) / (2 sin^2 beta) = - d cot beta $ <eq:dprop>

as in @eq:dprop, so that

$ Delta d = d dot cot beta dot sigma(beta) $ <eq:dd>

with $sigma(beta)$ in radians. In @eq:dd the $cot beta$ factor is why the high-order reflections are the
accurate ones.

== Worked example: the $K_beta$ first-order reflection

```
per-scan beta        : 6.4377   6.4437   6.4488 deg
mean beta            : 6.4432 deg
sigma(beta)          : 0.0055 deg = 9.618e-05 rad
lambda_lit (Mo Kb1)  : 63.23 pm
d  = 1 x 63.23 / (2 sin 6.4432 deg)      = 281.729 pm
cot(6.4432 deg)                          = 8.8550
delta_d = 281.729 x 8.8550 x 9.618e-05   = 0.2399 pm
```

== All six reflections, and the combination

The inputs are collected in @tab:m-bragg.

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto),
    hd[Line], hd[$n$], hd[$beta$ / deg], hd[$sigma(beta)$ / deg], hd[$cot beta$],
      hd[$d$ / pm], hd[$Delta d$ / pm],
    [$K_beta$],  [1], [6.4432],  [0.0055], [8.8550], [281.729], [0.2399],
    [$K_alpha$], [1], [7.2597],  [0.0092], [7.8500], [281.206], [0.3538],
    [$K_beta$],  [2], [12.9697], [0.0065], [4.3419], [281.729], [0.1385],
    [$K_alpha$], [2], [14.6006], [0.0057], [3.8389], [281.936], [0.1077],
    [$K_beta$],  [3], [19.6767], [0.0162], [2.7965], [281.680], [0.2230],
    [$K_alpha$], [3], [22.2224], [0.0308], [2.4477], [281.873], [0.3709],
  ),
  caption: [Every input to the spacing and its uncertainty.],
) <tab:m-bragg>

The six reflections are independent measurements of the same quantity, so they are averaged and
their uncertainties combined in quadrature before dividing by $N = 6$:

```
d_mean  = (281.729 + 281.206 + 281.729 + 281.936 + 281.680 + 281.873) / 6
        = 281.692 pm

delta_d = sqrt(0.2399^2 + 0.3538^2 + 0.1385^2 + 0.1077^2 + 0.2230^2 + 0.3709^2) / 6
        = sqrt(0.400818) / 6  =  0.6331 / 6  =  0.1055 pm

REPORTED: d = 281.69 +- 0.11 pm
```

= Experiment 1(ii): the point-selection algorithm

== The algorithm

The bremsstrahlung rises from zero at $lambda_min$, climbs roughly linearly, and then bends over
towards the continuum maximum. Only the linear stretch may be fitted. The selection rule is fixed
in advance and applied identically at all ten voltages, with no per-voltage judgement:

```
 1.  average the repeat scans point by point        ->  mean(i)
 2.  background b = mean of the first N_BG = 5 points of that average
       (these lie at wavelengths shorter than lambda_min, where no
        bremsstrahlung can exist, so they measure background alone)
 3.  net(i) = mean(i) - b
 4.  threshold = N_MIN / dt,  with N_MIN = 50 counts
       (a point qualifies only if its net rate carries at least 50 counts
        in the dwell time; sqrt(50) = 7.1, so this is a ~7 sigma detection
        and cannot fire on a background fluctuation.  Dividing by dt makes
        the rule independent of whether the scan used 10 s or 20 s steps)
 5.  first = the FIRST index with net > threshold
 6.  fit indices first .. first + N_FIT - 1, with N_FIT chosen PER VOLTAGE
       (see below; it runs from 5 to 7 points)
 7.  ordinary least squares on those 5 points  ->  slope m, intercept c
 8.  lambda_min = -c/m, the x-intercept of that line
```

== Choosing the number of fitted points

The onset is a smooth curve and the straight line is a tangent approximation to it, so no number of
points gives a statistically good fit. Tested against Poisson errors, $chi^2 \/ "dof"$ runs to
several hundred at the higher voltages even with only three points, and cannot be used to select
$N$. The number is taken instead from how $lambda_min$ itself behaves as the fit is extended one
point at a time.

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto, auto, auto),
    hd[$U$ / kV], hd[$N$=3], hd[4], hd[5], hd[6], hd[7], hd[8], hd[9], hd[chosen],
    [18], [68.013], [68.152], [*68.180*], [68.132], [67.979], [67.815], [67.483], [5],
    [20], [61.388], [61.426], [*61.512*], [61.441], [61.361], [61.144], [60.874], [5],
    [22], [56.797], [57.061], [57.147], [57.230], [*57.248*], [57.213], [57.038], [7],
    [24], [51.986], [52.201], [52.366], [*52.419*], [52.408], [52.359], [52.248], [6],
    [26], [48.093], [48.294], [48.387], [48.400], [*48.403*], [48.325], [48.164], [7],
    [28], [44.113], [44.288], [44.344], [*44.348*], [44.302], [44.207], [44.054], [6],
    [30], [43.182], [43.271], [*43.271*], [43.208], [43.120], [42.959], [42.717], [5],
    [32], [40.302], [40.389], [*40.448*], [40.399], [40.321], [40.165], [39.962], [5],
    [34], [37.389], [37.601], [37.677], [*37.718*], [37.673], [37.589], [37.426], [6],
    [35], [36.340], [36.437], [36.475], [*36.520*], [36.498], [36.368], [36.180], [6],
  ),
  caption: [$lambda_min$ in pm as the fit is extended. The peak of each row is in bold and is the
    number of points adopted. Where the peak is flat the larger $N$ is taken, as at $30$ kV.],
) <tab:nfit>

Every row in @tab:nfit rises, peaks and falls. Below the peak the fit is statistics-limited and
adding a point sharpens the slope. Above it the fit is curvature-limited: the line is no longer a
tangent at the onset but a chord across a bending curve, the chord is shallower than the tangent,
and a shallower slope through the same early points drags the x-intercept to shorter wavelength.
The peak is the crossover, and therefore the largest number of points that are genuinely linear.

Taking the peak rather than a fixed count changes $h$ from $6.6984$ to
$6.7018 times 10^(-34)$ J s, a shift of $0.05$ percentage points, because the individual
adjustments are a few tenths of a picometre in both directions and largely cancel in the fit for
$A$. The reason for adopting it is that the count is then derived from the data rather than
asserted.

The settings live in `analysis/scripts/constants.py` as `N_BACKGROUND`, `ONSET_MIN_COUNTS`
and `ONSET_N_FIT_BY_VOLTAGE`. Their effect on the final answer is tabulated in
`analysis/results/exp1_duane_hunt_summary.txt`: across thresholds of $30$ to $120$ counts and
$N_"fit"$ of $4$ to $6$, $h$ moves between $6.61$ and $6.73 times 10^(-34)$ J s.

== The fit error on $lambda_min$

The standard fit uncertainties are @eq:fiterr. For a least-squares line $y = m x + c$ through
$n$ points, with
$overline(x)$ the mean abscissa and $S_(x x) = sum (x_i - overline(x))^2$,

$ s^2 = (sum_i (y_i - m x_i - c)^2) / (n - 2), quad
  "var"(m) = s^2 / S_(x x), quad
  "var"(c) = s^2 (1/n + overline(x)^2 / S_(x x)), quad
  "cov"(m, c) = - (s^2 overline(x)) / S_(x x) $ <eq:fiterr>

Because $lambda_min = -c \/ m$ depends on both fitted parameters, the covariance term in
@eq:lamerr must be kept:

$ (partial lambda_min) / (partial c) = - 1/m, quad
  (partial lambda_min) / (partial m) = c / m^2 $

$ "var"(lambda_min) = ("var"(c)) / m^2 + (c^2 "var"(m)) / m^4
  - (2 c dot "cov"(m, c)) / m^3 $ <eq:lamerr>

== Worked example: $U = 35$ kV

```
dt = 10 s  ->  threshold = 50/10 = 5.00 /s        background b = 11.790 /s
N_FIT = 6 at this voltage (see the selection table above)

fitted points (lambda / pm, net rate / s^-1):
      36.3975      17.5100
      37.3798      69.5600
      38.3620     195.2600
      39.3440     318.7600
      40.3260     429.0100
      41.3078     556.1100

n = 6      xbar = 38.8529      Sxx = 16.8777
m = 113.3136 /s/pm             c = -4138.1886 /s
residuals: +31.3656  -27.8915  -13.4857  -1.2667  -2.2841  +13.5624

s^2    = 2134.3637 / 4                        = 533.5909
var(m) = 533.5909 / 16.8777                   = 31.615104
var(c) = 533.5909 x (1/6 + 38.8529^2/16.8777) = 47813.338918
cov    = -533.5909 x 38.8529 / 16.8777        = -1228.337121

lambda_min = -(-4138.1886)/113.3136           = 36.5198 pm

d(lam)/dc = -1/m  = -0.008825
d(lam)/dm = c/m^2 = -0.322290

var(lam) = (-0.008825)^2 x 47813.338918
         + (-0.322290)^2 x 31.615104
         + 2 x (-0.008825) x (-0.322290) x (-1228.337121)
         = 0.020329

delta_lambda_min = sqrt(0.020329) = 0.1426 pm
```

== All ten voltages

Every onset fit is given in @tab:m-onset.

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
    hd[$U$ / kV], [18], [20], [22], [24], [26], [28], [30], [32], [34], [35],
    hd[$Delta t$ / s], [20], [20], [20], [20], [20], [20], [10], [10], [10], [10],
    hd[$b$ / s#super[-1]], [0.550], [0.770], [1.205], [1.920], [3.315], [5.881], [5.820],
      [7.210], [9.490], [11.790],
    hd[first $lambda$ / pm], [68.74], [61.89], [57.00], [52.10], [48.18], [44.25], [43.27],
      [40.33], [37.38], [36.40],
    hd[$m$ / s#super[-1]pm#super[-1]], [6.31], [11.31], [16.08], [23.00], [32.79], [43.15], [68.85],
      [87.25], [100.65], [113.31],
    hd[$lambda_min$ / pm], [68.180], [61.512], [57.248], [52.419], [48.403], [44.348], [43.271],
      [40.448], [37.718], [36.520],
    hd[$Delta lambda_min$ / pm], [0.107], [0.110], [0.188], [0.246], [0.175], [0.162], [0.140],
      [0.179], [0.219], [0.143],
  ),
  caption: [Every onset fit. The background rises with voltage because scattered radiation
    increases; the slope rises because the continuum intensity does.],
) <tab:m-onset>

== Propagation to $A$ and then to $h$

The Duane-Hunt relation forces the line through the origin, so the estimator is @eq:Afit. The
ten voltages are weighted equally, for the same reason the four foils are in the Moseley fit. Each
$Delta y_i$ is the fit error of one onset extrapolation, which says how tightly five to seven
points define a line and not whether that line reaches the true limit, so weighting by it would let
whichever onset happened to be best defined dominate $A$.

$ A = (sum_i x_i y_i) / (sum_i x_i^2), quad x = 1/U, quad y = lambda_min $ <eq:Afit>

```
sum(x^2)  = 0.01591250        sum(x y) = 19.954356
A         = 19.954356 / 0.01591250            = 1254.005 pm kV
```

Two uncertainties can be put on that slope, and they disagree by a factor of six.

*Route 1, propagating the per-point errors.* Differentiating @eq:Afit with respect to each measured
$y_i$ gives $partial A \/ partial y_i = x_i \/ sum x^2$, so with independent errors @eq:Aerr
follows:

$ Delta A = sqrt(sum_i (x_i Delta y_i)^2) / (sum_i x_i^2) $ <eq:Aerr>

```
sum (x dy)^2                                  = 4.331e-04
dA_prop   = sqrt(4.331e-04) / 0.01591250      = 1.3078 pm kV
```

*Route 2, from the scatter of the ten points.* The residuals $r_i = y_i - A x_i$ about the fitted
line are, in pm and in order of rising voltage,

```
-1.4865  -1.1883  +0.2480  +0.1683  +0.1716
-0.4376  +1.4706  +1.2605  +0.8359  +0.6911

sum r^2   = 8.860312
s^2       = 8.860312 / (10 - 1)               = 0.9844791 pm^2
dA_scat   = sqrt(0.9844791 / 0.01591250)      = 7.8656 pm kV
```

The ratio of the two is $7.8656 \/ 1.3078 = 6.0$, so $chi^2$ per degree of freedom is $36$. The
per-point errors account for one part in thirty-six of the spread that is actually there, which is
a statement about the data and not about the arithmetic. $Delta A = 7.87$ pm kV is thus the
figure carried forward, this being the standard treatment of a fit whose $chi^2$ far exceeds its
degrees of freedom.

Finally $h = A e \/ c$, where $A$ in pm kV is converted to m V by $times 10^(-9)$. Since $e$ and
$c$ are exact, the relative uncertainty passes straight through, $Delta h \/ h = Delta A \/ A$:

```
h       = 1254.005 x 1e-9 x 1.602176634e-19 / 299792458 = 6.701763e-34 J s
dh      = 7.8656   x 1e-9 x 1.602176634e-19 / 299792458 = 4.203623e-36 J s

REPORTED: h = (6.702 +- 0.042)e-34 J s
          |h - h_SI| / dh = 0.075693e-34 / 0.042036e-34 = 1.80 sigma

for comparison, route 1:
dh_prop = 1.3078   x 1e-9 x 1.602176634e-19 / 299792458 = 6.989416e-37 J s
          |h - h_SI| / dh_prop                          = 10.8 sigma
```

The $10.8 sigma$ figure is what route 1 gives, and it is the reason route 2 is used. A quoted
uncertainty that puts the answer eleven standard deviations from an exactly defined constant is
reporting the wrong quantity. Two independent signs confirm it. The unconstrained fit returns an
intercept of $+3.69$ pm where the Duane-Hunt relation admits none, and at $18$ and $20$ kV the measured onset
falls $0.70$ pm and $0.48$ pm short of $h c \/ e U$, a wavelength no photon from this tube can
have. Both say the extrapolation does not reach the true limit, and neither is visible in
$Delta A_"prop"$.

One further sensitivity belongs here, because it is a choice and not a propagation. Weighting the
ten voltages by $1 \/ Delta y_i^2$ instead of equally gives

```
A_weighted   = 1245.6 pm kV    ->  h = 6.6567e-34 J s   (+0.46 %)
A_unweighted = 1254.0 pm kV    ->  h = 6.7018e-34 J s   (+1.14 %)
```

so the estimator alone moves the answer by two thirds of a percentage point, six times the 0.10%
that route 1 quotes as its uncertainty. The unweighted figure is the one reported.

= Experiment 2: the transmission analysis

== Forming the transmission

The tube output is not constant across a session. The two $10$ s reference scans, recorded before
the In block and again before the Zr block, differ by a factor of $0.905$ over the strong points.
Each foil is therefore divided by the reference recorded next to it in time rather than by one
common reference:

#figure(
  tbl((auto, auto, auto), align: left + horizon,
    hd[Foil], hd[Reference used], hd[Why],
    [In], [ref1, $10$ s], [recorded immediately before the In scans],
    [Zr], [ref2, $10$ s], [recorded immediately before the Zr scans],
    [Mo], [mean of the three $5$ s scans], [recorded in the same block as Mo],
    [Ag], [mean of the three $5$ s scans], [recorded in the same block as Ag],
  ),
  caption: [Reference pairing. Mixing these up shifts every transmission by up to 10 per cent.],
) <tab:m-refs>

The pairing is set out in @tab:m-refs. All scans are first put on the common angular grid $3.80 degree$ to $8.00 degree$ by matching
angles, never by row index, since the scans do not all start at the same angle. The foil's repeat
scans are averaged point by point, then $T(i) = overline(R)_"foil" (i) \/ R_"ref" (i)$.

== Locating the edge

No curve is fitted. The edge is found by its own steepness and then by linear interpolation to the
half-height, which is the standard definition of an absorption edge position:

```
 1.  compute all forward steps  T(i+1) - T(i)  across the whole scan
 2.  j = index of the LARGEST such step
       (no prior knowledge of where the edge should be is used; for all four
        foils this lands on the K edge)
 3.  T_lo = mean of the 3 points ending at j        (the pre-edge level)
     T_hi = mean of the 3 points starting at j+1    (the post-edge level)
 4.  T_half = (T_lo + T_hi) / 2
 5.  walk forward from j to the first k with T(k+1) >= T_half
 6.  interpolate linearly between the two bracketing points:
       lambda_K = lam(k) + (T_half - T(k)) x (lam(k+1) - lam(k))
                                           / (T(k+1)  - T(k))
 7.  repeat steps 1-6 for each individual scan of that foil;
     sigma(lambda_K) = sample standard deviation of those results
```

The number of points averaged on each side is `EDGE_N_SIDE = 3` in `constants.py`.

== Worked example: the Ag foil

```
largest step lies between lam = 48.18 and 49.16 pm   (index j = 11)

   lam =  45.23   T = 0.1540
   lam =  46.21   T = 0.1401   <- T_lo
   lam =  47.20   T = 0.1616   <- T_lo
   lam =  48.18   T = 0.2735   <- T_lo, and also k
   lam =  49.16   T = 0.4686   <- T_hi
   lam =  50.14   T = 0.5820   <- T_hi
   lam =  51.12   T = 0.5893   <- T_hi

T_lo   = (0.1401 + 0.1616 + 0.2735)/3 = 0.1917
T_hi   = (0.4686 + 0.5820 + 0.5893)/3 = 0.5466
T_half = (0.1917 + 0.5466)/2          = 0.3692

crossing lies between T(11) = 0.2735 and T(12) = 0.4686, so

lambda_K = 48.18 + (0.3692 - 0.2735) x (49.16 - 48.18) / (0.4686 - 0.2735)
         = 48.658 pm

per-scan lambda_K : 48.609   48.691   48.678
sigma(lambda_K)   : 0.044 pm
```

== All four foils

The complete set of inputs is @tab:m-edges.

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto),
    hd[Foil], hd[$T_"lo"$], hd[$T_"hi"$], hd[$T_"half"$], hd[per-scan $lambda_K$ / pm],
      hd[$lambda_K$ / pm], hd[$sigma$ / pm],
    [Zr], [0.1941], [0.5631], [0.3786], [68.29, 68.30, 68.29], [68.293], [0.010],
    [Mo], [0.0609], [0.2354], [0.1482], [61.35, 61.40, 61.45], [61.399], [0.054],
    [Ag], [0.1917], [0.5466], [0.3692], [48.61, 48.69, 48.68], [48.658], [0.044],
    [In], [0.0187], [0.1050], [0.0618], [43.80, 43.88, 43.90], [43.859], [0.054],
  ),
  caption: [Every input to the Moseley fit. The Zr scans repeat exceptionally well, which is why
    the fit below is deliberately left unweighted.],
) <tab:m-edges>

== Propagation to the Rydberg constant

The Moseley ordinate is $y = lambda_K^(-1 \/ 2)$, so

$ (partial y) / (partial lambda_K) = - 1/2 lambda_K^(-3 \/ 2)
  quad arrow.r quad
  Delta y = 1/2 lambda_K^(-3 \/ 2) sigma(lambda_K) $ <eq:yerr>

#figure(
  tbl((auto, auto, auto, auto, auto),
    hd[Foil], hd[$Z$], hd[$lambda_K$ / pm], hd[$y$ / m#super[-1/2]], hd[$Delta y$ / m#super[-1/2]],
    [Zr], [40], [68.293], [121007.6], [8.67],
    [Mo], [42], [61.399], [127620.3], [55.73],
    [Ag], [47], [48.658], [143358.6], [64.67],
    [In], [49], [43.859], [150998.0], [92.90],
  ),
  caption: [The Moseley fit inputs after propagation through @eq:yerr.],
) <tab:m-moseley>

The straight line $y = a Z + b$ is fitted *unweighted*. Weighting by $1 \/ (Delta y)^2$ would be
correct if the $Delta y$ measured accuracy, but they measure repeatability only and happen to
differ fivefold between foils for no physical reason; weighting would hand Zr most of the leverage
and move $R$ from $1.0816$ to $1.0614 times 10^7$ m#super[-1]. The uncertainties are instead
propagated through the unweighted estimator. With $overline(Z)$ the mean atomic number and
$S_(Z Z) = sum (Z_i - overline(Z))^2$,

$ (partial a) / (partial y_i) = (Z_i - overline(Z)) / S_(Z Z), quad
  (partial b) / (partial y_i) = 1/N - (overline(Z) (Z_i - overline(Z))) / S_(Z Z) $ <eq:abgrad>

as in @eq:abgrad, and $"var"(a)$, $"var"(b)$, $"cov"(a,b)$ follow from @eq:quad over the four
points. The fit inputs after propagation are listed in @tab:m-moseley.

```
Zbar = 44.50      Szz = 53.0
a = 3288.73 m^-0.5          b = -10602.2 m^-0.5

da/dy_i : -0.084906  -0.047170  +0.047170  +0.084906
db/dy_i : +4.028302  +2.349057  -1.849057  -3.528302

var(a) = 78.9712          -> sd(a) = 8.887
var(b) = 140091.5150      -> sd(b) = 374.288
cov(a,b) = -3319.9394
```

Finally $R = a^2$ and $sigma_K = - b \/ a$, with uncertainties @eq:Rerr:

$ Delta R = 2 a dot "sd"(a), quad
  Delta sigma_K = sqrt(("var"(b)) / a^2 + (b^2 "var"(a)) / a^4
  - (2 b dot "cov"(a,b)) / a^3) $ <eq:Rerr>

```
R  = 3288.726^2                        = 1.081572e7 1/m
dR = 2 x 3288.726 x 8.887              = 5.845e4   1/m

REPORTED: R = (1.0816 +- 0.0058)e7 1/m
          -1.44 % from CODATA, 2.7 sigma

sigma_K  = 10602.2 / 3288.726          = 3.2238
var(sig) = 0.011049
REPORTED: sigma_K = 3.22 +- 0.11
```

= Reproducing all of it

```
python analysis/scripts/run_all.py          # parse, build workbooks, fit, plot
python analysis/scripts/05_error_trace.py   # print every intermediate value
```

The second script writes `analysis/results/ERROR_TRACE.txt`, which contains the full version of
every table above: all six reflections with their per-scan angles, all ten onset fits with their
fitted points and covariance matrices, and all four foils with their transmission values around the
edge. The Excel workbooks in `data_excel/` hold the same arithmetic as live formulas, so the chain
from angle to wavelength to mean to background to net rate to transmission can also be checked cell
by cell.
