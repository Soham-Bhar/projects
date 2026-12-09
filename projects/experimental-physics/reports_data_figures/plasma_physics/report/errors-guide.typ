// ─────────────────────────────────────────────────────────────────────────────
//  Handbook: where every error figure in the report comes from
//  Companion to REPORT.typ — Soham Bhar
// ─────────────────────────────────────────────────────────────────────────────

#set document(title: "Error Figures: How Each One Is Obtained", author: "Soham Bhar")
#set page(paper: "a4", margin: (top: 1.6cm, bottom: 1.6cm, left: 1.7cm, right: 1.7cm),
          numbering: "1")
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true, leading: 0.72em)
#set heading(numbering: "1.")
#set math.equation(numbering: "(1)")

#let C-sec = rgb("#1f4e79")
#let C-note = rgb("#92400e")

#show heading.where(level: 1): it => block(above: 1.3em, below: 0.7em)[
  #set text(size: 13.5pt, weight: "bold", fill: C-sec); #it
]
#show heading.where(level: 2): it => block(above: 0.9em, below: 0.5em)[
  #set text(size: 11.5pt, weight: "bold", fill: C-sec); #it
]

#let note(body) = block(width: 100%, inset: 7pt, radius: 3pt,
  fill: rgb("#fffbeb"), stroke: 0.6pt + C-note)[
  #text(size: 9.5pt, fill: C-note)[#body]]

#let tbl(cols, ..cells) = text(size: 10pt)[#table(
  columns: cols, stroke: 0.5pt, inset: 5pt,
  fill: (col, row) => if row == 0 { luma(210) } else if calc.odd(row) { luma(245) } else { white },
  ..cells)]
#let hd(it) = text(weight: "bold")[#it]

#align(center)[
  #v(0.3em)
  #text(size: 19pt, weight: "bold")[Error Figures: How Each One Is Obtained]
  #v(0.3em)
  #text(size: 12.5pt)[Companion handbook to the Paschen curve report]
  #v(0.2em)
  #text(size: 12.5pt)[Soham Bhar #h(0.8em)]
  #v(0.5em)
  #line(length: 100%, stroke: 0.7pt)
]
#v(0.5em)

#block(inset: 9pt, radius: 3pt, fill: luma(246), stroke: 0.5pt + luma(180))[
  #text(size: 10pt)[
  *Scope.* Every uncertainty, tolerance and comparison statistic quoted in the report, and where it
  came from. Section 2 disposes of the ones that are plain quadrature of the three instrumental
  errors. Sections 3 to 9 cover the figures that needed something more: a derivative, a fit, a
  correlation argument, or a judgement about whether the quoted error is credible at all.
  Section 10 covers numbers that look like errors but are not.
  ]
]

// ─────────────────────────────────────────────────────────────────────────────
= The three inputs
// ─────────────────────────────────────────────────────────────────────────────

Everything in the report is built from three instrumental uncertainties. Statistical terms, meaning
the scatter of the repeat readings, are deliberately excluded. Fit uncertainties are excluded
except where a quantity is itself the output of a fit, which is covered in #link(<sec:fit>)[§7].

#tbl((0.14fr, 0.16fr, 0.70fr),
  hd[Symbol], hd[Value], hd[Where it comes from],
  [$delta p$], [0.5 hPa], [The DVR 2 gauge displays whole hPa, so the reading carries one digit of
    ambiguity. 0.5 hPa is 50 Pa.],
  [$delta d$], [0.005 mm], [Half the least count of the micrometer. The usual convention for a
    scale you read directly.],
  [$delta U$], [5 V], [Not the meter. See #link(<sec:du>)[§1.1].],
)

== Why $delta U$ is 5 V and not the meter resolution <sec:du>

This is the only input that is not read off an instrument's specification, so it is the one most
likely to be challenged.

The PeakTech 2010DMM displays a bare integer on the 1000 V range, so its resolution is 1 V. If
resolution were the limit, $delta U$ would be 1 V. It is not, because a larger effect sits on top
of it. Breakdown needs a seed electron, which arrives at a random time, so a supply ramped faster
than that statistical lag crosses the true $U_"br"$ before the avalanche starts and the peak-hold
captures too high a value. The manual's instruction to stay under 1 V s#super[-1] exists for
exactly this reason, and the report records that time pressure made it impossible to hold that rate
throughout.

Two independent checks support 5 V as the right order. It comfortably exceeds the 1 V resolution,
so it is the dominant voltage term. And the scatter of the repeat readings at a fixed gap, which is
precisely the quantity a random ramp-rate overshoot should produce, has a mean standard deviation
of 2.41 V over all runs, with a median of 1.53 V and a maximum of 19.3 V. A quoted $delta U$ of
5 V sits a factor of two above the mean scatter, which is a defensible conservative choice.

#note[*Why the scatter is not used directly as $delta U$.* It would be the more empirical choice,
but it is a statistical quantity and the error model is instrumental by construction. It is quoted
here as corroboration only. An earlier draft of the analysis used $delta U = 5$ mV, which the
scatter immediately falsified at 482 times too small.]

// ─────────────────────────────────────────────────────────────────────────────
= The figures obtained by plain quadrature
// ─────────────────────────────────────────────────────────────────────────────

The following are straightforward applications of
$ r_Q^2 = sum_i (partial ln Q \/ partial ln x_i)^2 r_(x_i)^2 $
with $r_x = delta x \/ x$, and need no further comment. Because every relation involved is a pure
product or quotient, each partial logarithmic derivative is $plus.minus 1$ and the relative errors
simply add in quadrature.

- *$p d$ in any form.* $r_(p d) = sqrt(r_p^2 + r_d^2)$. This underlies the horizontal error bars on
  the minima in Figure 3(b).
- *$E \/ p = U \/ (0.1 p d)$.* $r_(E\/p) = sqrt(r_U^2 + r_p^2 + r_d^2)$. Used to decide which points
  fall outside the stated validity range of the ionisation law.
- *$B = U_"min" \/ (p d)_"min"$, the final column of Table 2.*
  $r_B = sqrt(r_U^2 + r_p^2 + r_d^2)$, giving $plus.minus 20$, $plus.minus 20$ and
  $plus.minus 30$ V $("Pa" dot "m")^(-1)$ at 5, 6 and 8 hPa.

In all three the pressure term dominates heavily. $r_p$ runs from 6.25% at 8 hPa to 12.5% at 4 hPa,
against $r_d$ below 0.4% and $r_U$ about 1.2%. Anything involving $p d$ is therefore a measurement
of the gauge as much as of the discharge.

// ─────────────────────────────────────────────────────────────────────────────
= The uncertainty on where the minimum lies
// ─────────────────────────────────────────────────────────────────────────────

*Figures:* $plus.minus 0.2$, $plus.minus 0.02$ and $plus.minus 0.04$ mm on $d$ at the minimum, in
Table 2.

The micrometer sets the gap to $plus.minus 0.005$ mm, but that is not the uncertainty in *where the
minimum is*. The minimum was located by taking the lowest point on a discrete grid of gaps, and the
curve is nearly flat near the bottom, so the grid spacing and the flatness both matter far more
than how precisely each gap was set.

The figure quoted is obtained by fitting a parabola to the seven points bracketing each minimum and
taking the vertex. For $U = a d^2 + b d + "const"$ the vertex sits at

$ d_"vertex" = - b \/ (2 a) , $

and its uncertainty follows from the covariance matrix of the quadratic fit, keeping the
correlation between $a$ and $b$ because they are strongly anticorrelated:

$ (delta d_"vertex") / d_"vertex" = sqrt( ("var" b) / b^2 + ("var" a) / a^2
  - (2 "cov"(a, b)) / (a b) ) . $

The results are 5 to 30 times the micrometer figure. The vertex also sits slightly away from the
grid point in each case, most noticeably at 5 hPa where the grid gives 4.400 mm and the parabola
4.613 mm, which is why quoting four significant figures on the grid value would not be credible.

#note[Because $delta p$ still dominates $(p d)_"min"$, folding this in changes those error bars
only slightly, from $plus.minus 2.2$ to $plus.minus 2.3$ hPa$dot$mm at 5 hPa. Its real effect is on
the honesty of the quoted gap, and it moves the collapse test from 5.1 to 4.8 standard deviations.]

// ─────────────────────────────────────────────────────────────────────────────
= The uncertainty on $gamma$
// ─────────────────────────────────────────────────────────────────────────────

*Figures:* $+7.6%$ on the adopted $gamma$; the per-pressure $+0.09$, $+0.10$, $+0.13$ on
$1.23$, $1.39$, $1.67 times 10^(-3)$; and the much larger errors on the position route.

$gamma$ never appears in the physics directly. It enters only through

$ K = ln(1\/gamma + 1) , quad "so" quad gamma = 1 \/ (e^K - 1) . $

So the error must be propagated through that inversion with an explicit derivative rather than by
quadrature of ratios. Differentiating,

$ (d gamma) / (d K) = - e^K / (e^K - 1)^2 = - gamma (1 + gamma) , $ <eq:deriv>

where the compact right-hand form follows from substituting $e^K = (1 + gamma)\/gamma$. Converting
to relative errors gives the rule used everywhere in the report:

$ r_gamma = (1 + gamma) K r_K approx K r_K . $ <eq:amp>

== Reading @eq:amp: the exponential amplification

The factor $K$ is the whole story of this experiment's precision. At the measured $K = 6.56$, any
relative error in the input is multiplied by 6.6 on its way to $gamma$. A 1% error in $U_"min"$
becomes 6.6% in $gamma$; a factor of two error in $K$ becomes three orders of magnitude in $gamma$.
This single factor explains why the four routes to $gamma$ span four orders of magnitude while the
underlying measurements agree far better than that.

== What $r_K$ is for each route

#tbl((0.30fr, 0.34fr, 0.36fr),
  hd[Route], hd[$r_K$], hd[Consequence],
  [Depth of minimum, $K = U_"min" A \/ (e B)$], [$r_K = r_U$ only. $A$ and $B$ are taken as exact.],
    [$delta U$ is the sole input, so no quadrature occurs at all and the result is one-sided.],
  [Position of minimum, $K = A (p d)_"min" \/ e$], [$r_K = sqrt(r_p^2 + r_d^2)$. $delta U$ does not
    enter.], [Dominated by the gauge, giving 48% to 162% across the three complete runs, and values consistent with zero.],
  [Linearisation], [From the fit, see #link(<sec:fit>)[§7].], [78% to 110%.],
  [Non-linear fit], [From the covariance matrix, see #link(<sec:nlsq>)[§8].], [About 29%.],
)

// ─────────────────────────────────────────────────────────────────────────────
= One-sided errors: magnitude and sign handled separately
// ─────────────────────────────────────────────────────────────────────────────

*Figures:* $U_"br" = U_"meas"^(+0)_(-delta U)$, and $gamma = 1.43^(+0.11)_(-0) times 10^(-3)$.

$delta U$ is a bias, not a scatter. A discharge physically cannot strike below the true breakdown
voltage, because the Townsend criterion is not satisfied there at any waiting time. Above it, the
only obstacle is waiting for a seed electron. So the error runs in one direction only: every
reading is an upper bound on the true $U_"br"$.

The report handles this by separating the two things an error carries.

*The magnitude* enters the quadrature sums exactly like the other two terms, wherever it meets
them. That happens only in $B$ and $E\/p$.

*The sign* is carried separately, and only shows up where $delta U$ dominates. In $B$ and $E\/p$
the pressure term is an order of magnitude larger, so dropping $r_U$ changes the limit by under 2%
of the error itself and the symmetric form is quoted. In $gamma$ by the depth route $delta U$ is
the only input, so the asymmetry is total and the result is quoted one-sided.

The direction reverses between the two quantities. $gamma$ falls as $U_"min"$ rises, by @eq:deriv,
so a $U_"min"$ biased high gives a $gamma$ biased low. An upper bound on $U_"br"$ is therefore a
*lower* bound on $gamma$.

#note[*Averaging does not help.* The usual argument that repeated readings reduce error by
$sqrt(N)$ applies to random scatter. A ramp-rate overshoot has the same sign every time, so three
readings carry the same bias as one.]

// ─────────────────────────────────────────────────────────────────────────────
= Combining across the three pressures
// ─────────────────────────────────────────────────────────────────────────────

*Figure:* the $+0.11 times 10^(-3)$ on the adopted $gamma$.

The adopted value is the mean of the depth-route $gamma$ at 5, 6 and 8 hPa. Its error is *not* the
usual $sqrt(sum delta_i^2) \/ N$, because that formula assumes the three errors are independent.
They are not. The same ramp-rate bias acted on all three runs with the same sign, so they are
fully correlated and add linearly:

$ delta gamma_"adopted" = 1/N sum_i delta gamma_i quad "rather than" quad
  1/N sqrt(sum_i delta gamma_i^2) . $

For these three values that is $1.08 times 10^(-4)$ against $6.3 times 10^(-5)$, so treating them
as independent would have understated the error by a factor of $sqrt(3)$.

#note[The general rule: quadrature is for independent errors, linear addition for fully correlated
ones. Ask whether the underlying cause is shared. Here it is one supply ramped by one operator.]

// ─────────────────────────────────────────────────────────────────────────────
= Fit errors on the linearisation <sec:fit>
// ─────────────────────────────────────────────────────────────────────────────

*Figures:* $plus.minus 40$, $plus.minus 30$, $plus.minus 30$ on $B$ in Table 3, and
$plus.minus 0.7$, $plus.minus 0.9$, $plus.minus 1.7 times 10^(-4)$ on $gamma$.

For a quantity that is the output of a fit, the fit uncertainty is the dominant term by
construction, so the blanket exclusion of statistical terms cannot apply. These are the one
exception in the report.

== The ordinary least squares variances

Fitting $y = m x + c$ with $y = d \/ U_"br"$ and $x = ln d$ over $n$ points, with
$S_(x x) = sum (x_i - macron(x))^2$ and $s^2 = sum "residual"^2 \/ (n - 2)$:

$ "var"(m) = s^2 / S_(x x), quad "var"(c) = s^2 (1/n + macron(x)^2 / S_(x x)), quad
  "cov"(m, c) = - s^2 macron(x) / S_(x x) . $

The covariance term is essential and is retained. $B$ depends on the slope alone,
$r_B = sqrt(r_m^2 + r_p^2)$, but $K$ depends on the ratio $c \/ m$, so

$ "var"(ln K) = r_p^2 + ("var" c)/m^2 + (c^2 "var" m)/m^4 - (2 c "cov"(m,c))/m^3 . $

Dropping the last term would badly misstate $gamma$, because $m$ and $c$ are anticorrelated here
with correlation coefficients of $-0.87$, $-0.79$ and $-0.66$.

== How large they are, and why they are floors

The slope is well determined, $delta m \/ m$ about 5%, which is smaller than $r_p$. So including
fit errors inflates the bars by only 1.1 to 1.5 times. The intercept is the weak parameter,
$delta c \/ c$ reaching 194% at 5 hPa where $c$ is near zero, and $gamma$ comes from the intercept.
That is why two of the three $gamma$ values are consistent with zero.

#note[*These are floors, not estimates.* The formulae above assume the residuals are independent
random scatter. They are not: the residuals have a lag-1 autocorrelation of 0.92 to 0.95, meaning
the data trace a smooth curve that the straight line cannot follow. The effective number of
independent points is of order one rather than 19 to 25, which would inflate the quoted errors by a
further factor of 4.4 to 5.0. Even then the linearisation and depth routes remain 1.7 to 3.9
standard deviations apart, so the disagreement between routes is systematic, not a matter of
under-quoted precision.]

// ─────────────────────────────────────────────────────────────────────────────
= Fit errors on the non-linear fit <sec:nlsq>
// ─────────────────────────────────────────────────────────────────────────────

*Figure:* about $plus.minus 29%$ on $gamma$ from this route.

The fit of $U_"br" = U_"min" x \/ (1 + ln x)$ returns a covariance matrix for the two free
parameters. The standard errors are the square roots of its diagonal, giving $delta U_"min"$ of 12
to 14 V and $delta (p d)_"min"$ of about 0.04 Pa$dot$m. Only $(p d)_"min"$ feeds $gamma$, through
$K = A (p d)_"min" \/ e$, so @eq:amp applies with $r_K = delta (p d)_"min" \/ (p d)_"min"$.

This route is better conditioned in $gamma$ than the linearisation, because its $K$ is smaller and
its relative parameter error is about 4.6%. It is nevertheless not adopted, because the fitted
curve shape is visibly wrong, with rms residuals of 65 to 77 V and fitted minima 21 to 90 V below
the measured ones.

// ─────────────────────────────────────────────────────────────────────────────
= Comparison statistics
// ─────────────────────────────────────────────────────────────────────────────

These are not uncertainties on a measurement but statements about whether two numbers disagree.
Each is a difference divided by the quadrature sum of the two errors.

#tbl((0.30fr, 0.40fr, 0.30fr),
  hd[Statistic], hd[How it is formed], hd[Meaning],
  [4.8 standard deviations, on the failure of the curves to collapse],
    [$(22.0 - 10.4) \/ sqrt(2.3^2 + 0.7^2)$ hPa$dot$mm, the two extreme $(p d)_"min"$],
    [The gauge uncertainty cannot explain the spread.],
  [21 standard deviations, on $U_"min"$ against the handbook 327 V],
    [$(434.2 - 327) \/ 5$ V], [See the note below.],
  [1.7 to 3.9 standard deviations, depth route against linearisation],
    [Difference over quadrature sum, with the autocorrelation inflation of
     #link(<sec:fit>)[§7] applied], [The routes genuinely disagree.],
)

#note[*A large $n sigma$ is a verdict on the error bar first.* The 21 standard deviations on
$U_"min"$ does not mean the measurement is 21 times worse than its error. It means the quoted error
is not the whole uncertainty. Three things are missing from it: the repeat scatter of 2.41 V, the
run-to-run spread in $gamma$ of 31% against a propagated 7.6%, and systematic effects such as the
cathode surface condition and the gauge calibration, which are not in the budget at all. The report
quotes the discrepancy in $U_"min"$ as 32.8% alongside the factor of five in $gamma$ for this
reason: the percentage is the honest measure of agreement.]

== Spread as an uncertainty estimate

Where the propagated error is much smaller than the observed scatter between independent runs, the
scatter is the better estimate. The adopted $gamma$ carries $+7.6%$ propagated but the three
pressures spread over 31%, a factor of four larger. The report quotes both and says which is which.
The same logic applies to $U_"min"$, whose 4.7% spread across pressures is the realistic figure
rather than the 5 V instrumental bound.

// ─────────────────────────────────────────────────────────────────────────────
= Numbers that look like errors but are not
// ─────────────────────────────────────────────────────────────────────────────

Several percentages in the report are sensitivity or robustness figures. They answer "how much does
the answer move if I change this choice?", not "how well is this measured".

#tbl((0.26fr, 0.14fr, 0.60fr),
  hd[Figure], hd[Value], hd[What it is],
  [Tabulation sensitivity], [0.45%],
    [How much the adopted $gamma$ moves between the two published sets of air constants. $gamma$
     depends on them only through the ratio $A\/B$, which differs by 0.068% between the two.
     Amplified by $K = 6.56$ via @eq:amp that is 0.45%, even though the two values of $B$ differ by
     78%. Both $gamma$ values must be computed from the same $U_"min"$ or the comparison is
     meaningless.],
  [Offset scan], [30%],
    [How sharply the gauge offset is pinned. Any offset between 3.0 and 4.0 hPa brings the mean
     $(p d)_"min"$ within 30% of the handbook value, so landing near it is weak corroboration
     rather than confirmation of 3.74 hPa specifically.],
  [Residual spread after correction], [24%],
    [What remains of the 68% spread in $(p d)_"min"$ after the best single offset. It is the
     evidence that one constant offset is not the whole story.],
  [Validity-cut sensitivity], [315 to 433],
    [The range over which fitted $B$ moves as the $E\/p$ cut is varied from strict to absent. The
     data cannot choose the window, which is why no fitted route is adopted.],
  [Asymmetry check], [under 2%],
    [How much the upper and lower limits of $B$ and $E\/p$ differ once the one-sided $delta U$ is
     combined with the symmetric terms. Small enough that the symmetric form is quoted.],
)

// ─────────────────────────────────────────────────────────────────────────────
= Where each figure is computed
// ─────────────────────────────────────────────────────────────────────────────

#tbl((0.30fr, 0.70fr),
  hd[File], hd[Produces],
  [`Uncertainties` sheet of the workbook],
    [The three inputs as editable cells, and every propagated figure of §2 and §4 as a live
     formula. Changing one input updates the whole sheet.],
  [`errors.py`], [The same propagation in Python, written to `error_numbers.json`. Cross-checked
     cell by cell against the workbook.],
  [`review2.py`], [The parabola vertices of §3, and the scan behind the offset sensitivity.],
  [`fit_errors.py`], [The least squares variances, the covariance term, the autocorrelation
     inflation and the route-against-route comparison of §7.],
  [`validity_cut_test.py`], [The fit-window sensitivity of §10.],
  [`verify_report.py`], [Re-extracts every number quoted in the report and checks it against the
     above.],
)
