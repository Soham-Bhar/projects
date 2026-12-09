// ─────────────────────────────────────────────────────────────────────────────
//  PC3193 Experimental Physics — Plasma Physics: The Paschen Curve
//  Lab Report — Soham Bhar
// ─────────────────────────────────────────────────────────────────────────────

#set document(
  title: "Plasma Physics: The Paschen Curve",
  author: "Soham Bhar",
)

#set page(
  paper: "a4",
  margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
  numbering: "1",
)

#set text(font: "New Computer Modern", size: 12pt)
#set par(justify: true, leading: 0.8em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: "Equation")

// ---- Colour palette ---------------------------------------------------------
#let C-toc-title    = rgb("#0000ff")
#let C-toc-entry    = rgb("#000080")
#let C-abs-bg       = rgb("#f0fdf4")
#let C-abs-border   = rgb("#000000")
#let C-tbl-header   = luma(210)
#let C-tbl-stripe   = luma(245)
#let C-callout-fg   = rgb("#92400e")
#let C-callout-bg   = rgb("#fffbeb")
#let C-callout-line = rgb("#b45309")

#show figure.caption: set text(size: 10pt)

// ---- Helpers ----------------------------------------------------------------
#let tbl(cols, ..cells) = text(size: 10pt)[#table(
  columns: cols, stroke: 0.5pt, inset: 5pt,
  fill: (col, row) => if row == 0 { C-tbl-header }
                      else if calc.odd(row) { C-tbl-stripe } else { white },
  ..cells,
)]

#let hd(it) = text(weight: "bold")[#it]

#let pending(body) = rect(
  width: 100%, inset: 9pt, radius: 4pt, fill: C-callout-bg,
  stroke: (paint: C-callout-line, thickness: 0.8pt, dash: "dashed"),
)[
  #text(weight: "bold", fill: C-callout-fg, size: 10pt)[RESULTS PENDING]
  #v(0.2em)
  #text(style: "italic", fill: C-callout-fg, size: 10pt)[#body]
]

#let ref-entry(num, body) = {
  grid(columns: (1.8em, 1fr), gutter: 0pt, align(right)[[#num]], h(0.5em) + body)
  v(0.35em)
}

// ─────────────────────────────────────────────────────────────────────────────
// Title block
// ─────────────────────────────────────────────────────────────────────────────
#align(center)[
  #v(0.5em)
  #text(size: 24pt, weight: "bold")[Plasma Physics: The Paschen Curve]
  #v(0.4em)
  #text(size: 18pt)[PC3193: Experimental Physics]
  #v(0.3em)
  #text(size: 16pt)[Soham Bhar #h(1em) Student ID:]
  #v(0.3em)
  #text(size: 16pt)[19 October 2026]
  #v(0.8em)
  #line(length: 100%, stroke: 0.8pt)
]



#show outline.entry: it => text(size: 12pt, weight: "bold", fill: C-toc-entry)[#it]
#align(center)[
  #outline(
    title: [#text(size: 22pt, weight: "bold", fill: C-toc-title)[Contents] #v(1.2em)],
    indent: 1.5em, depth: 2,
  )
]

#pagebreak()

// ─────────────────────────────────────────────────────────────────────────────
// Abstract
// ─────────────────────────────────────────────────────────────────────────────
#rect(width: 100%, inset: 11pt, radius: 4pt,
      fill: C-abs-bg, stroke: 0.5pt + C-abs-border)[
  #align(center)[#text(weight: "bold", size: 14pt)[Abstract]]
  #v(0.3em)
  #text(size: 11pt)[
  The breakdown voltage of air between parallel plate electrodes was measured as a function of
  electrode separation at four pressures, 4, 5, 6 and 8 hPa, over gaps from 0.20 to 5.60 mm, with
  three repeat determinations at each gap and 281 readings in total. The resulting Paschen
  curves reproduce the expected form, falling steeply at small $p d$, passing through a minimum and
  rising again. The minimum breakdown voltage is 423.3 V at 8 hPa, 435.7 V at 6 hPa and 443.7 V at
  5 hPa, a spread of 4.7%, consistent with the Townsend prediction that $U_"min"$ is fixed by the
  gas constants and the second Townsend coefficient alone and is independent of pressure. The
  position of the minimum does not obey the same scaling. The product $(p d)_"min"$ falls from 22.0
  to 10.4 hPa$dot$mm between 5 and 8 hPa, varying as $p^(-1.63)$ where Townsend scaling requires
  $p^0$, so the four curves do not collapse onto a single function of $p d$. A gap offset of
  $+3.87$ mm would reconcile them but implies $gamma approx 10^(-13)$, whereas a constant 3.74 hPa overstatement by the pressure gauge largely
  does reconcile them and matches the 4 hPa below which the gauge would not read. The second Townsend coefficient was obtained by three routes. The depth
  of the measured minimum gives $gamma = 1.43 times 10^(-3)$, a linearisation of the Paschen
  function gives $0.6$ to $2.2 times 10^(-4)$, and a non-linear least squares fit of the Paschen
  function gives $3.2 times 10^(-4)$ to $2.6 times 10^(-3)$. The first is adopted, giving
  $gamma = 1.43^(+0.11)_(-0) times 10^(-3)$, because $U_"min"$ is measured directly and is the
  quantity theory predicts to be pressure independent.
  The adopted value lies a factor of 2.6 to 5.0 below the $3.7$ to $7.2 times 10^(-3)$ implied by
  the handbook minimum for air, which follows from a 32.8% excess in $U_"min"$ amplified by the
  exponential dependence of $gamma$ on the breakdown parameter.
  ]
]

#v(1em)

// ─────────────────────────────────────────────────────────────────────────────
= Background and Objectives
// ─────────────────────────────────────────────────────────────────────────────

== The underlying physics <sec:physics>

A gas between two electrodes is normally an insulator. Applying a sufficiently strong electric
field $E$ causes a self sustaining discharge, in which every charge carrier generates at least one
replacement before it is neutralised. The voltage at which this becomes possible is the breakdown
voltage $U_"br"$. Because the electrons are some four orders of magnitude lighter than the ions,
they acquire far larger kinetic energies in the field and are responsible for essentially all of
the ionisation.

*Ionisation and the first Townsend coefficient.* An electron drifting along the field ionises a
neutral molecule whenever it arrives at a collision with more than the ionisation energy. The
first Townsend coefficient $alpha$ counts these ionising events per unit length. An avalanche
starting at the cathode and travelling a distance $x$ therefore leaves

$ N_e = e^(alpha x), quad N_i = e^(alpha x) - 1 $ <eq:avalanche>

electrons and ions, the ion count being smaller by one because no ion is produced at the starting
point.

*Secondary emission and the second Townsend coefficient.* The avalanche alone is not a discharge,
because the electrons are swept into the anode and the process stops. It becomes self sustaining
only if the $e^(alpha x) - 1$ positive ions of @eq:avalanche, drifting back to the cathode,
liberate fresh electrons there. The
probability that one ion releases one electron is the second Townsend coefficient $gamma$. The
mechanism is the Auger effect, in which the energy released when the ion recombines with a
conduction electron ejects a second electron, provided that energy exceeds the work function of
the cathode. An avalanche crossing the full gap $d$ thus returns

$ N_(e,"sec") = gamma (e^(alpha d) - 1) $ <eq:secondary>

electrons to the cathode, and the discharge sustains itself when @eq:secondary reaches unity. This
is the Townsend breakdown criterion,

$ gamma (e^(alpha d) - 1) = 1 . $ <eq:criterion>

Because $gamma$ is a property of the cathode surface rather than of the gas, it depends on the
electrode material, its oxide layer and its cleanliness, and it is not calculable from first
principles, and no determination for a cathode of unknown material and surface condition could be
traced in the sources consulted here.

*The Paschen function.* Experiment shows that $alpha \/ p$ is a function of $E \/ p$ alone, and for
nitrogen it takes the form

$ alpha / p = A e^(-B p \/ E) , $ <eq:townsend>

with $A$ and $B$ constants of the gas. Air is 78% nitrogen and @eq:townsend is taken to apply to it
with the air constants of Table 1 of [1], $A = 20$ $("Pa" dot "m")^(-1)$ and $B = 487$
V $("Pa" dot "m")^(-1)$. That table omits the volt from $B$, but @eq:townsend requires
$B p \/ E$ to be dimensionless, so $B$ carries the units of $E \/ p$. The approximation is stated
to hold for $E \/ p$ below about
1140 V $("Pa" dot "m")^(-1)$, a restriction that matters for this experiment and is returned to in
@sec:linear.

Between parallel plates the field is uniform, so $E = U_"br" \/ d$. Substituting @eq:townsend into
@eq:criterion and solving for the voltage gives the Paschen function,

$ U_"br" = (B p d) / (ln((A p d) / (ln(1\/gamma + 1)))) . $ <eq:paschen>

The breakdown voltage therefore depends on $p$ and $d$ only through their product. Differentiating
@eq:paschen locates the minimum and its position,

$ U_"min" = e B / A ln(1/gamma + 1) , quad (p d)_"min" = e / A ln(1/gamma + 1) , quad (E/p)_"min" = B , $ <eq:minimum>

where $e = 2.71828$. Writing $K = ln(1\/gamma + 1)$ and $x = p d \/ (p d)_"min"$ reduces
@eq:paschen to the compact form

$ U_"br" = U_"min" x / (1 + ln x) , $ <eq:compact>

which is used for the curve fitting of @sec:nlsq. Two features of @eq:compact are used throughout
this report. The function diverges at $x = 1\/e$, so no breakdown is possible below
$p d = (p d)_"min" \/ e$ at any voltage. And both $U_"min"$ and $(p d)_"min"$ are independent of
pressure, so curves taken at different pressures should superpose when plotted against $p d$.

#figure(
  image("figures/fig_theory.png", width: 70%),
  caption: [The Paschen function of @eq:compact in normalised form, identical for every gas and
  every pressure. The left branch rises because a thin gas offers too few ionising collisions, the
  right branch because a dense gas robs the electron of energy between collisions, and the
  competition between the two fixes the minimum. Breakdown is impossible to the left of the pole at
  $p d = (p d)_"min" \/ e$.],
) <fig:theory>

== Objectives

1. Measure the breakdown voltage $U_"br"$ of air as a function of electrode gap $d$ at several
   fixed pressures $p$.
2. Plot and compare the resulting Paschen curves against $d$ and against $p d$, and test whether
   they collapse onto a single curve as Townsend theory requires.
3. Determine the second Townsend coefficient $gamma$, by more than one route, and compare with
   values implied by the literature.
4. Account for the shape of the curve, the existence of the minimum and the way the minimum moves
   with pressure.

// ─────────────────────────────────────────────────────────────────────────────
= Experimental Setup and Procedure
// ─────────────────────────────────────────────────────────────────────────────

== Apparatus

The apparatus is the PHYWE plasma physics experiment [3]. It is shown
in @fig:setup and its components are listed in @tab:apparatus.

#figure(
  grid(
    columns: (1.12fr, 0.88fr), gutter: 7pt, align: bottom,
    image("images/full_setup.jpg", width: 100%),
    image("images/closeup_withplasma.png", width: 100%),
  ),
  caption: [*(a)* The assembled apparatus, numbered as in @tab:apparatus. The pressure gauge (6)
  reads 6 hPa and the multimeter (4) holds 569 V. *(b)* The discharge chamber through its
  viewport, with the glow discharge struck between the electrodes. The luminous column fills the
  gap and sits off the chamber axis, which is where the plane electrodes face each other.],
) <fig:setup>

#figure(
  tbl((0.06fr, 0.27fr, 0.67fr),
    hd[No.], hd[Component], hd[Description],
    [1], [Rotary vane vacuum pump],
      [Ultimate
       pressure $5 times 10^(-2)$ mbar, far below the 4 to 8 hPa used here.],
    [2], [Plasma physics experimental set],
      [Evacuable chamber containing two plane parallel electrodes, viewed through the window in
       @fig:setup(b). One electrode is fixed, the other is driven by a micrometer screw of 0 to
       6 mm travel which sets the gap $d$. Plane electrodes are used so that the field is uniform
       and no corona forms at sharp edges.],
    [3], [Plasma physics operating unit],
      [Supplies the variable DC electrode voltage, operated in continuous (cont.) rather
       than pulsed mode.],
    [4], [Digital multimeter],
      [PeakTech 2010DMM, reading the electrode voltage on the 1000 V DC range at 1 V resolution.
       Its peak hold function captures $U_"br"$ at the instant of breakdown, when the discharge
       current collapses the voltage.],
    [5], [Fine pressure control valve],
      [Admits air to set the chamber pressure. Also opened before the pump is switched off, to
       prevent back flow of oil vapour into the chamber.],
    [6], [Pressure gauge],
      [Vacuubrand DVR 2, reading the chamber pressure $p$ directly in hPa.],
  ),
  caption: [Principal components of the experimental setup, numbered as in @fig:setup(a).],
) <tab:apparatus>

== Procedure

The general procedure followed the lab manual [1]. Only the settings used and the deliberate
deviations are recorded here.

The chamber was evacuated and the pressure set with the fine control valve. For each
gap the voltage was raised with the peak hold function active until a glow discharge appeared, as
in @fig:setup(b), the voltage was then reduced until it extinguished, and the held peak was
recorded as
$U_"br"$. Three readings were taken at
each gap, with a fourth at two of the 6 hPa gaps, giving 281 readings in total.

Measurements were made at 4, 5, 6 and 8 hPa rather than at the 2, 4 and 6 hPa suggested in the
manual. The gap at which a discharge could first be struck at the maximum available voltage rises
steeply as the pressure falls, from below 0.20 mm at 6 hPa to 0.50 mm at 5 hPa and 2.90 mm at
4 hPa, which places the corresponding threshold at 2 hPa outside the 6 mm travel of the micrometer.
The 6 and 8 hPa runs therefore cover the full gap list of 29 values from 0.20 to 5.60 mm, the 5 hPa
run 25 values from 0.50 mm, and the 4 hPa run only 10 values from 2.90 mm. The last was taken as a
check on the pressure dependence rather than as a determination.

The first reading of the 5 hPa and 4 hPa runs, 770.3 V
and 769.7 V, lies at the 764 V ceiling of the supply. These are determinations of the smallest gap
that will ignite at full voltage rather than measurements of $U_"br"$, and they are treated as such
throughout.

== Treatment of uncertainties <sec:errors>

Three instrumental uncertainties are carried. The pressure gauge reads on a hPa scale, giving
$delta p = 50$ Pa, or 0.5 hPa. The micrometer contributes half its least count,
$delta d = 0.005$ mm. The breakdown voltage carries $delta U = 5$ V, set not by the resolution of
the multimeter, which is 1 V on this range, but by the rate at which the supply was ramped. Statistical and fit uncertainties,
the standard deviation of the repeats at each gap and the slope and intercept errors of
@sec:linear, are excluded where the instrumental terms below dominate them. The slope and intercept of the
linearisation are the exception, since for anything derived from a fit the fit error is the dominant
term by construction. The gas constants
$A$ and $B$ are taken as exact.

Terms are combined in quadrature through the partial derivatives of each relation. Writing
$r_x = delta x \/ x$ for the relative error in $x$,

$ r_(p d) = sqrt(r_p^2 + r_d^2), quad r_(E\/p) = r_B = sqrt(r_U^2 + r_p^2 + r_d^2), $ <eq:quad>

the second applying to $E\/p = U \/ (p d)$ and to $B = U_"min" \/ (p d)_"min"$, both quotients. The
second Townsend coefficient needs its derivative taken explicitly. From $gamma = 1 \/ (e^K - 1)$,

$ (d gamma) / (d K) = - e^K / (e^K - 1)^2 = - gamma (1 + gamma), quad "so" quad r_gamma = (1 + gamma) K r_K , $ <eq:dgamma>

with $r_K = r_U$ by the depth route of @eq:gamma and $r_K = sqrt(r_p^2 + r_d^2)$ by the position
route. The factor $K$ in @eq:dgamma is the exponential amplification discussed in @sec:interp, and
at the measured $K = 6.56$ it multiplies any relative error in $U_"min"$ by 6.6.

*The voltage error is one-sided.* A discharge cannot strike below the true breakdown voltage,
because below it the Townsend criterion @eq:criterion is not satisfied at any waiting time. Above
it the discharge still needs a seed electron, which arrives at a random time, so a supply ramped
faster than that statistical lag crosses $U_"br"$ before the avalanche starts. Every reading is therefore an
upper bound, $U_"br" = U_"meas"^(+0)_(-delta U)$, and averaging repeats does
not reduce the bias because it has the same sign every time. Since $gamma$ falls as $U_"min"$ rises,
the bound runs the other way, $gamma = gamma_"meas"^(+delta gamma)_(-0)$.

Combining a one-sided with a symmetric term makes the total error asymmetric, but only where
$delta U$ matters. In $B$ and $E\/p$ the pressure term is an order of magnitude larger, so dropping
$r_U$ from @eq:quad changes the limit by under 2% of the error itself and the symmetric form is
quoted. In $gamma$ by the depth route $delta U$ is the only input, so no quadrature arises and the
result is quoted one-sided. Averaging the three pressures adds their $delta gamma$ linearly, not in
quadrature, because the same ramp bias acts on every run with the same sign.

// ─────────────────────────────────────────────────────────────────────────────
= Results
// ─────────────────────────────────────────────────────────────────────────────

All analysis was carried out on the mean of the repeat readings at each gap. Pressures are quoted
in hPa and gaps in mm, so the product $p d$ appears in hPa$dot$mm in the figures and is converted
to the SI units of the gas constants, Pa$dot$m, by $(p d)["Pa" dot "m"] = 0.1 times p["hPa"] times
d["mm"]$ wherever $A$ or $B$ enters.

== Breakdown voltage against gap and against $p d$

#figure(
  image("figures/fig_paschen.png", width: 100%),
  caption: [Measured Paschen curves at four pressures, stars marking the minimum of each. *(a)* The
  minimum moves to smaller gaps as the pressure rises, from 4.40 mm at 5 hPa to 1.30 mm at 8 hPa.
  *(b)* Plotted against $p d$ the four curves should superpose, and they do not. Error bars on the
  minima are $delta(p d)$ horizontally and the one-sided $delta U$ vertically.],
) <fig:paschen>

Every run reproduces the qualitative form of @fig:theory. The 4 hPa run is plotted throughout but
no quantity is derived from it. @tab:minima collects the minimum of each of the remaining three
curves. They agree on the depth of the minimum to 4.7% but place it at values of $p d$ that differ
by more than a factor of two.

#figure(
  tbl((auto, auto, auto, auto, auto),
    hd[$p$ / hPa], hd[$U_"min"$ / V], hd[$d$ at minimum / mm],
    hd[$(p d)_"min"$ / hPa$dot$mm], hd[$B = U_"min" \/ (p d)_"min"$ / V $("Pa" dot "m")^(-1)$],
    [5], [443.7], [$4.4 plus.minus 0.2$], [$22 plus.minus 2$], [$200 plus.minus 20$],
    [6], [435.7], [$3.10 plus.minus 0.02$], [$18.6 plus.minus 1.6$], [$230 plus.minus 20$],
    [8], [423.3], [$1.30 plus.minus 0.04$], [$10.4 plus.minus 0.7$], [$410 plus.minus 30$],
  ),
  caption: [Minimum of each Paschen curve that reached one. Every $U_"min"$ is an upper bound
  carrying the one-sided $-5$ V of @sec:errors. The gap error is not the micrometer's
  $plus.minus 0.005$ mm but the uncertainty in where the minimum lies on a discrete grid, taken from
  a local parabola and 5 to 30 times larger. By @eq:minimum the final column should equal 487 $("Pa" dot "m")^(-1)$ in all
  three rows, and the quoted errors are far too small to let it.],
) <tab:minima>

The final column of @tab:minima assumes nothing. By @eq:minimum,
$U_"min" \/ (p d)_"min" = B$ exactly, $A$ and $gamma$ cancelling, so it is a determination of a gas
constant that is independent of the cathode, of $gamma$ and of every tabulated value, and
@eq:minimum identifies it with $(E\/p)_"min"$. It gives 202, 234 and 407 V $("Pa" dot "m")^(-1)$ at
5, 6 and 8 hPa, a factor of 2.02 across the three, where @eq:minimum requires one number.

@eq:compact also forbids breakdown below $p d = (p d)_"min" \/ e$, which at fixed pressure is the
gap $d_"min" \/ e$. That threshold is 1.62, 1.14 and 0.48 mm at 5, 6 and 8 hPa, yet discharges were
struck at 0.50, 0.20 and 0.20 mm, between 2.4 and 5.7 times further in, with 12, 11 and 4 points of
each run inside the region @eq:compact forbids at any voltage. The comparison uses the measured
minimum and nothing else, so no choice of $A$, $B$ or $gamma$ removes it, and neither does any
recalibration of pressure, since the minimum and the threshold scale with $p$ in the same way.

Fitting a power law to the three complete runs gives $d_"min" prop p^(-2.63)$ against the $p^(-1)$
of @eq:minimum, equivalently $(p d)_"min" prop p^(-1.63)$ against $p^0$. Carrying $delta p$ through
@eq:quad gives $(p d)_"min" = 22.0 plus.minus 2.3$ hPa$dot$mm at 5 hPa against
$10.4 plus.minus 0.7$ at 8 hPa, a difference of $11.6 plus.minus 2.4$, or 4.8 standard
deviations.

== Linearisation of the Paschen function <sec:linear>

Rearranging @eq:paschen with $d$ in mm and $p$ in hPa gives a form linear in $ln d$,

$ d / U_"br" = (ln d + ln(0.1 A p \/ K)) / (0.1 B p) , quad K = ln(1/gamma + 1) , $ <eq:linear>

so a plot of $d \/ U_"br"$ against $ln d$ has slope $m = 10 \/ (B p)$ and intercept
$c = m ln(0.1 A p \/ K)$, from which $B = 10 \/ (m p)$ and $K = 0.1 A p e^(-c\/m)$ follow without
assuming the tabulated value of $B$.

Much of the left branch lies outside the stated validity range of @eq:townsend. The ratio $E \/ p$
reaches 5846 V $("Pa" dot "m")^(-1)$ at the smallest 6 hPa gap, five times the quoted limit of
1140 V $("Pa" dot "m")^(-1)$. Points above that limit are excluded from every fit in this report,
as @fig:linear marks. 
#figure(
  image("figures/fig_linear.png", width: 64%),
  caption: [Linearisation of @eq:linear. Filled symbols are the points used, open symbols those
  excluded by the $E\/p$ criterion, and the straight lines are the least squares fits of
  @tab:linear. The fitted points lie close to straight lines, but the residuals of the 5 and 6 hPa
  runs curve systematically rather than scattering.],
) <fig:linear>

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto, auto),
    hd[$p$ / hPa], hd[$n$], hd[$d$ range / mm], hd[$m$ / mm V#super[-1]],
    hd[$c$ / mm V#super[-1]], hd[$R^2$], hd[$B$ / V $("Pa" dot "m")^(-1)$], hd[$gamma$],
    [5], [19], [1.10 to 5.60], [0.006390], [0.000172], [0.9596], [$310 plus.minus 40$],
      [$(0.6 plus.minus 0.7) times 10^(-4)$],
    [6], [22], [0.80 to 5.60], [0.005455], [0.001389], [0.9582], [$310 plus.minus 30$],
      [$(0.9 plus.minus 0.9) times 10^(-4)$],
    [8], [25], [0.50 to 5.60], [0.003834], [0.002466], [0.9509], [$330 plus.minus 30$],
      [$(2.2 plus.minus 1.7) times 10^(-4)$],
  ),
  caption: [Least squares fits of @eq:linear, restricted to points with
  $E\/p lt.eq 1140$ V $("Pa" dot "m")^(-1)$. The slope gives $B$ without reference to the tabulated
  value, and the intercept then gives $gamma$. The errors combine $delta p$ with the fit errors of
  @sec:errors. At 5 and 6 hPa $gamma$ is consistent with zero, the intercept being the parameter
  that the curvature of @fig:linear destroys first.],
) <tab:linear>

== Non-linear fit of the Paschen function <sec:nlsq>

@eq:compact was fitted to each run by non-linear least squares on $U_"br"$, with $U_"min"$ and
$(p d)_"min"$ as the two free parameters. Fitting @eq:paschen directly in $B$ and $K$ is ill
conditioned because of the pole at $A p d = K$, whereas the parameters of @eq:compact are the two
directly observable properties of the curve. $B$ and $gamma$ follow from
$B = U_"min" \/ (p d)_"min"$ and $K = A (p d)_"min" \/ e$.

#figure(
  image("figures/fig_nlsq.png", width: 64%),
  caption: [Non-linear fits of @eq:compact to each run, shown against the handbook Paschen minimum
  for air, 327 V at $p d = 0.760$ Pa$dot$m [2]. The fitted curves have a deeper and narrower minimum than the measurements,
  which are flat over a wide range of $p d$. The 4 hPa points are plotted but not fitted.],
) <fig:nlsq>

#figure(
  tbl((auto, auto, auto, auto, auto, auto),
    hd[$p$ / hPa], hd[fitted $U_"min"$ / V], hd[fitted $(p d)_"min"$ / Pa$dot$m],
    hd[$B$ / V $("Pa" dot "m")^(-1)$], hd[$gamma$], hd[rms residual / V],
    [5], [422.3], [1.095], [385.6], [$3.17 times 10^(-4)$], [65.1],
    [6], [381.5], [0.975], [391.2], [$7.66 times 10^(-4)$], [76.8],
    [8], [332.9], [0.810], [411.0], [$2.58 times 10^(-3)$], [76.7],
  ),
  caption: [Non-linear least squares fits of @eq:compact over the same points used in @tab:linear.
  The rms residuals of 65 to 77 V on the three complete runs quantify the mismatch visible in
  @fig:nlsq.],
) <tab:nlsq>

== The second Townsend coefficient

@eq:minimum offers two routes to $gamma$ from the measured minimum alone, one through its depth and
one through its position,

$ K = (U_"min" A) / (e B) quad "and" quad K = (A (p d)_"min") / e , quad gamma = 1 / (e^K - 1) . $ <eq:gamma>

@tab:gamma collects these alongside the two fitted routes.

#figure(
  tbl((1.3fr, 1fr, 1fr, 1fr),
    hd[Route], hd[5 hPa], hd[6 hPa], hd[8 hPa],
    [depth of minimum, @eq:gamma], [$1.23^(+0.09)_(-0) times 10^(-3)$],
      [$1.39^(+0.10)_(-0) times 10^(-3)$], [$1.67^(+0.13)_(-0) times 10^(-3)$],
    [position of minimum, @eq:gamma], [$(0.9 plus.minus 1.5) times 10^(-7)$],
      [$(1.1 plus.minus 1.3) times 10^(-6)$], [$(4.8 plus.minus 2.3) times 10^(-4)$],
    [linearisation, @tab:linear], [$(0.6 plus.minus 0.7) times 10^(-4)$],
      [$(0.9 plus.minus 0.9) times 10^(-4)$], [$(2.2 plus.minus 1.7) times 10^(-4)$],
    [non-linear fit, @tab:nlsq], [$3.17 times 10^(-4)$],
      [$7.66 times 10^(-4)$], [$2.58 times 10^(-3)$],
  ),
  caption: [The second Townsend coefficient by four routes.
  The depth route is one-sided because $delta U$ is its only input, the position route symmetric
  because $delta U$ does not enter it. The position route returns values consistent with zero at 5
  and 6 hPa, and so does the linearisation, so neither is a determination. The non-linear fit
  carries $plus.minus 29%$ from its covariance matrix, omitted here for width. The depth route is adopted for the reasons given in paragraph (c) of
  @sec:interp.],
) <tab:gamma>

Averaging the depth route over the three complete runs gives the adopted value

$ gamma = 1.43^(+0.11)_(-0) times 10^(-3) , $

one-sided because $delta U$ is its only source, as @sec:errors sets out. At $+7.6%$ it is four
times smaller than the 31% spread across those three pressures.

// ─────────────────────────────────────────────────────────────────────────────
= Discussion
// ─────────────────────────────────────────────────────────────────────────────

== Summary of results

@tab:summary collects every determination against the reference values established in
@sec:literature.

#figure(
  tbl((1.5fr, 1.3fr, 1.5fr, 1.2fr),
    hd[Quantity], hd[Experimental], hd[Reference], hd[Discrepancy],
    [$U_"min"$ (5 to 8 hPa)], [$434.2^(+0)_(-5)$ V], [327 V [2]], [$+32.8%$, $21 sigma$],
    [$(p d)_"min"$ (5 to 8 hPa)], [10.4 to 22.0 hPa$dot$mm], [7.6 hPa$dot$mm [2]],
      [$times 1.4$ to $times 2.9$],
    [$B$ from @tab:linear, mean], [314.8 V $("Pa" dot "m")^(-1)$], [487 V $("Pa" dot "m")^(-1)$ [1]],
      [$-35.4%$],
    [$gamma$, adopted], [$1.43^(+0.11)_(-0) times 10^(-3)$],
      [$3.7$ to $7.2 times 10^(-3)$ [2]], [$times 2.6$ to $times 5.0$],
  ),
  caption: [All results against the reference values discussed in @sec:literature. The $gamma$ row
  is the exception: its reference is the sanity band implied by the handbook air minimum, not a
  tabulated constant, so the discrepancy beside it is indicative rather than a measured
  disagreement. Published $B$ for air spans 274 to 487 V $("Pa" dot "m")^(-1)$, and the 487 of [1]
  is adopted here with the alternative discussed in paragraph (d).],
) <tab:summary>

== Interpretation <sec:interp>

*(a) Why the curve has this shape, and why a minimum exists.* The breakdown condition
@eq:criterion fixes the product $alpha d$, not $alpha$ alone. At small $p d$ the gas is too thin, so
an electron crosses the gap making very few collisions, $alpha d$ is small, and $alpha$ can be
driven up only through a very large $E \/ p$, until below $p d = (p d)_"min" \/ e$ no voltage
suffices and @eq:compact diverges. At large $p d$ the mean free path is short, so the energy
$e E lambda$ gained between collisions falls below the ionisation threshold and most collisions are
elastic. Restoring the rate needs a larger $E$, and with $U_"br" = E d$ at large $d$ the voltage
climbs roughly in proportion to $p d$. 

*(b) Why the minimum moves with pressure, and why it moves too far.* @eq:minimum makes $U_"min"$ and
$(p d)_"min"$ functions of $A$, $B$ and $gamma$ alone, so raising the pressure should slide the
minimum to smaller gaps as $d_"min" prop p^(-1)$ while leaving its depth untouched. The depth
behaves as predicted, @tab:minima giving 443.7, 435.7 and 423.3 V at 5, 6 and 8 hPa, a spread of
4.7%, though those values fall monotonically with pressure, which theory does not allow and three
points cannot establish. The measured exponent is $d_"min" prop p^(-2.63)$, so $(p d)_"min"$ falls
by a factor of 2.1 instead of staying constant, and @fig:paschen(b) shows the curves failing to
superpose.

The quoted $delta p$ does not account for this, the two extreme minima being 4.8 standard
deviations apart, and the $gamma$-free column of @tab:minima shows the same failure in $B$ alone.
A gap offset of $+3.87$ mm would reconcile them arithmetically, to 1.1%, but such an offset is
highly unlikely the overall range of the micrometer is around 6 mm. Additionally, it is excluded by what it implies. It puts
$(p d)_"min"$ at 41.5 hPa$dot$mm, so $K = A (p d)_"min" \/ e = 30.5$ and
$gamma approx 5 times 10^(-14)$, which is not a secondary emission probability. A failure of
@eq:townsend is also plausible, since $A$ and $B$ hold only while $E \/ p$ is modest and the left
branch reaches 5846 V $("Pa" dot "m")^(-1)$ at 6 hPa, further beyond that limit the lower the
pressure. @sec:gauge takes up a third possibility, that the pressure was not what the gauge
displayed.

*(c) Why the four routes to $gamma$ disagree.* @tab:gamma spans four orders of magnitude, a
property of the method. $gamma$ enters @eq:paschen only through
$K = ln(1\/gamma + 1)$, so an error in $K$ is exponentially amplified, and at the measured
$K = 6.56$ a 1% error in $U_"min"$ moves $gamma$ by 6.6%. The routes rank by how directly they
measure $K$. The depth route is adopted because it uses $U_"min"$, read straight off @fig:paschen
and pressure independent to 4.7%. The position route uses $(p d)_"min"$, shown in (b) to be
unreliable, and returns values consistent with zero. Both fitted routes depend on the shape of the
whole curve, and @fig:nlsq shows that shape is wrong, with rms residuals of 65 to 77 V.

*(d) Robustness of the adopted value.* $gamma$ from the depth route depends on the gas constants
only through $A \/ B$, as @eq:gamma shows. Reference [1] gives 0.041068 and an independent tabulation for
air [4], $A = 11.25$ and $B = 273.8$, gives 0.041096, a difference of 0.068%. Amplified by
$K = 6.56$ that is a shift of 0.45% in $gamma$, although the two values of $B$ differ by 78%, so the
choice of tabulation costs seventeen times less than the 7.6% carried from $delta U$. $B$ itself is not robust in that way. Its mean of 314.8
V $("Pa" dot "m")^(-1)$ from @tab:linear is 35.4% below the 487 of [1] but only 15.0% above the
alternative of [4].

*(e) An application of the Townsend discharge.* The Geiger-Müller tube. One ion pair in the fill gas is driven into a Townsend avalanche by the strong radial
field at the thin central anode, so a single ionisation yields a pulse of several volts needing no
amplification. Gas filled surge arresters work the same way, their striking voltages read off a
Paschen curve.

== Evidence that the pressure gauge read high <sec:gauge>

Two bench observations, independent of any breakdown measurement, suggest the true pressures were
lower than displayed. The pump plate specifies an ultimate pressure of 0.05 hPa, eighty times below
the lowest reading obtained, yet the gauge would not fall below 4 hPa however far the fine valve was
closed, and its own range begins at 1 hPa [5]. A zero offset $c$ explains both at once, since it
makes $c$ the smallest attainable reading however good the pump is, so the floor measures the offset
directly at about 4 hPa. The breakdown data fix the same quantity independently: $(p d)_"min"$ must
not vary with pressure, and the offset that comes closest to making it constant is 3.74 hPa, within
7% of that floor. @tab:gauge shows what the correction does.

#figure(
  tbl((1.45fr, 1fr, 1fr, 1fr),
    hd[Quantity], hd[As read], hd[With $p - 3.74$ hPa], hd[Reference],
    [$(p d)_"min"$ spread, 5 to 8 hPa], [68%], [24%], [0],
    [$(p d)_"min"$ mean / hPa$dot$mm], [17.0], [6.0], [7.6 [2]],
    [$B$ from the minima / V $("Pa" dot "m")^(-1)$], [281], [730], [487 [1]],
    [$gamma$, position route], [$10^(-7)$ to $10^(-4)$], [0.6 to $1.7 times 10^(-2)$],
      [0.37 to $0.72 times 10^(-2)$],
    [$gamma$, depth route], [$1.43 times 10^(-3)$], [unchanged], [as above],
  ),
  caption: [Effect of subtracting a constant 3.74 hPa from every reading. The correction mends the
  $p d$ scaling and the position route. It does not mend $B$, which moves from 42% below the 487 of
  [1] to 50% above it.],
) <tab:gauge>

Three rows move the right way but are not three independent facts. Fixing $c$ to equalise the three
$(p d)_"min"$ also fixes their common value, and any $c$ between 3.0 and 4.0 hPa lands within 30% of
the handbook number, so the spread and the mean are one partial corroboration. The fourth row is a
deterministic function of the third through @eq:gamma and adds nothing, and it overshoots, two of
its three values sitting 2.4 times above the band and 4 to 12 times above the adopted depth-route
$gamma$, so the correction argued for here disagrees with the value the report adopts. The exponent
$d_"min" prop p^(-1.01)$ it produces is likewise the fitting condition restated. A
leak holding the chamber at 4 hPa is not excluded, only disfavoured, since it implies the gauge was
right and leaves $(p d)_"min"$ unexplained at 2.2 times the handbook value. The adopted $gamma$ is
untouched either way, the depth route using $U_"min"$ alone.

== Comparison with the literature <sec:literature>

No tabulated $gamma$ exists for this cathode, $gamma$ being a property of the surface rather than
of the gas, as set out in @sec:physics. A sanity band follows from the handbook air minimum,
7.6 hPa$dot$mm at 327 V [2]. The two parts of @eq:gamma give $7.20 times 10^(-3)$ from its depth and
$3.74 times 10^(-3)$ from its position, that pair implying $B = 430$ rather than the 487 of [1], so
the band runs from $3.7$ to $7.2 times 10^(-3)$. It is a band and not a reference, carrying whatever
cathode produced the handbook minimum, and both it and the alternative constants [4] come from one
secondary source not traced to its primaries.

The adopted $1.43^(+0.11)_(-0) times 10^(-3)$ lies a factor of 2.6 to 5.0 below that band. The only
measured input is $U_"min"$, 32.8% above 327 V, and the exponential of (c) turns that single excess
into the factor of five, so the percentage overstates the failure. The one-sided $delta U$ pushes
$gamma$ the right way, but closing the gap needs overshoots of 64.1 V and 107.2 V against the 5 V
quoted, 13 to 21 times too large. No published $gamma$ for an air-exposed cathode of unknown
material was found, so the band is the only check available and it is indicative.

== Limitations and suggested improvements

Much of each data set lies outside the validity range of @eq:townsend, the manual specifies neither
electrode material nor cleaning schedule so there is no target $gamma$ for this apparatus, the
pressure scale is in doubt by @sec:gauge, and the 764 V ceiling truncates every left branch.
Working at 12 to 20 hPa would bring the whole curve inside the validity window and under the
ceiling, but trades one limit for another, the minimum falling to 0.30 to 0.50 mm and the left
branch below 0.19 mm where $delta d$ reaches 3 to 5%. A cell with a longer gap reaches the same
$p d$ at resolvable separations, and a second gauge with pressures stepped finely between 4 and
12 hPa would separate instrumental drift in $(p d)_"min"$ from real. Therefore, the experiment is heavily limited by the equipment and the best way to improve the results would be to rerun the experiment with a different pressure gauge, after confirming the pipes are without leaks and cleaning the electrodes. Lastly, due to the time limitation it was not possible to always maintain a voltage sweep rate of 1 V/s since each reading would take upwards of 2 minutes at that rate and with over 250 readings, the data collection would span over several sessions. 

// ─────────────────────────────────────────────────────────────────────────────
= Conclusion
// ─────────────────────────────────────────────────────────────────────────────

The Paschen curve of air was measured at 4, 5, 6 and 8 hPa over gaps from 0.20 to 5.60 mm, and
every run reproduced the expected form. The depth of the minimum is pressure independent to 4.7%,
at 443.7, 435.7 and 423.3 V for 5, 6 and 8 hPa, which is the behaviour @eq:minimum requires. The
position of the minimum is not, falling as $(p d)_"min" prop p^(-1.63)$ instead of staying constant,
so the curves do not collapse onto a single function of $p d$. No credible gap offset accounts for
that, but a constant 3.74 hPa overstatement by the pressure gauge largely does, and it matches the
floor below which the gauge would not read, although it worsens $B$ and leaves a quarter of the
spread. Much of the left branch also lies outside the stated validity range of the ionisation law.

Of the four routes tried under objective 3, only the one through the depth of the minimum proved
usable, giving $gamma = 1.43^(+0.11)_(-0) times 10^(-3)$ against the $3.7$ to
$7.2 times 10^(-3)$ implied by the handbook air minimum. The other three returned values spanning
four orders of magnitude, because $gamma$ enters the Paschen function only through
$ln(1\/gamma + 1)$ and is exponentially sensitive to it. That same sensitivity turns the 32.8%
excess in $U_"min"$ into the factor of five, and the adopted value still falls within the
$10^(-3)$ to $10^(-2)$ band expected for air on an oxidised metal cathode. The instrumental
uncertainties cannot reconcile any of this, the gauge leaving the minima 4.8 standard deviations
apart and the ramp bias needing to be 13 to 21 times larger.

#v(1em)

// ─────────────────────────────────────────────────────────────────────────────
= References
// ─────────────────────────────────────────────────────────────────────────────

#set par(hanging-indent: 0em)

#ref-entry(1)[
  Teo, Y. S., & Teng, P. W. I. (2010). _Plasma Physics: Paschen Curve_ (Lab Manual).
  National University of Singapore.
]

#ref-entry(2)[
  Lieberman, M. A., & Lichtenberg, A. J. (2005). _Principles of Plasma Discharges and Materials
  Processing_ (2nd ed.). Wiley. Air minimum 327 V at $p d = 7.5 times 10^(-6)$ m$dot$atm, quoted
  from https://en.wikipedia.org/wiki/Paschen's_law.
]

#ref-entry(3)[
  PHYWE Systeme GmbH & Co. KG. _Plasma Physics: Paschen Curve_ (PHYWE series of publications).
]

#ref-entry(4)[
  Husain, E., & Nema, R. S. (1982). Analysis of Paschen curves for air, N#sub[2] and SF#sub[6]
  using the Townsend breakdown equation. _IEEE Transactions on Electrical Insulation_, 17(4),
  350–353. Values for air used here, $A = 112.50$ $("kPa" dot "cm")^(-1)$ and $B = 2737.50$
  V $("kPa" dot "cm")^(-1)$, are quoted from the Wikipedia Paschen's law entry, the primary paper
  being inaccessible.
]

#ref-entry(5)[
  VACUUBRAND GMBH. _DVR 2 digital vacuum gauge_. Measuring range 1 to 1100 hPa, ceramic diaphragm
  sensor, accuracy $<1$ mbar $plus.minus 1$ digit, as listed by the distributor AS ONE / MISUMI,
  https://in.misumi-ec.com/vona2/detail/223007855529/ 
]

#set par(hanging-indent: 0em)

// ─────────────────────────────────────────────────────────────────────────────
= AI Usage Declaration
// ─────────────────────────────────────────────────────────────────────────────

I declare that I have used AI in the preparation of this assignment. Claude (Anthropic) built the Typst template
this report is built with. Claude was also used for debugging when analysis scripts failed, 
when the typst script failed. Claude was also used to generate Figure 1. All the results, discussion, choice of analysis routes and error model, the physical
interpretation and the conclusions are my own.
