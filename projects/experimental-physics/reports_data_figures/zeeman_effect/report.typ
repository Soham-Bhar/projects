// ─────────────────────────────────────────────────────────────────────────────
//  PC3193 Experimental Physics — Zeeman Effect
//  Lab Report — Soham Bhar
// ─────────────────────────────────────────────────────────────────────────────

#set document(title: "Zeeman Effect", author: "Soham Bhar")

#set page(
  paper: "a4",
  margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
  numbering: "1",
)

#set text(font: "New Computer Modern", size: 12pt)
#set par(justify: true, leading: 0.8em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: "Equation")

// ── Colour palette ────────────────────────────────────────────────────────────
#let C-toc-title    = rgb("#0000ff")
#let C-toc-entry    = rgb("#000080")
#let C-abs-bg       = rgb("#f0fdf4")
#let C-abs-border   = rgb("#000000")
#let C-tbl-header   = luma(210)
#let C-tbl-stripe   = luma(245)
#let C-callout-fg   = rgb("#92400e")
#let C-callout-bg   = rgb("#fffbeb")
#let C-callout-line = rgb("#b45309")

// ── Figures and tables keep separate counters ───────────────────────────────
#show figure.caption: set text(size: 10pt)

// ── Layout helpers ───────────────────────────────────────────────────────────
#let tbl(cols, ..cells) = table(
  columns: cols, stroke: 0.5pt, inset: 6pt,
  fill: (col, row) => if row == 0 { C-tbl-header }
                      else if calc.odd(row) { C-tbl-stripe } else { white },
  ..cells,
)

#let ref-entry(num, body) = {
  grid(columns: (1.8em, 1fr), gutter: 0pt, align(right)[[#num]], h(0.5em) + body)
  v(0.3em)
}

// ── Title block ──────────────────────────────────────────────────────────────
#align(center)[
  #v(0.5em)
  #text(size: 24pt, weight: "bold")[Zeeman Effect]
  #v(0.4em)
  #text(size: 18pt)[PC3193: Experimental Physics]
  #v(0.3em)
  #text(size: 16pt)[Soham Bhar #h(1em) Student ID:]
  #v(0.3em)
  #text(size: 16pt)[November 1, 2026]
  #v(0.8em)
  #line(length: 100%, stroke: 0.8pt)
]
#v(1.2em)

#show outline.entry: it => text(size: 12pt, weight: "bold", fill: C-toc-entry)[#it]
#align(center)[
  #outline(
    title: [#text(size: 18pt, weight: "bold", fill: C-toc-title)[Contents] #v(1em)],
    indent: 1.5em, depth: 2,
  )
]

#v(1em)

// ── Abstract ─────────────────────────────────────────────────────────────────
#rect(width: 100%, inset: 11pt, radius: 4pt,
      fill: C-abs-bg, stroke: 0.5pt + C-abs-border)[
  #align(center)[#text(weight: "bold", size: 14pt)[Abstract]]
  #v(0.3em)
  #text(size: 11pt)[
    The normal Zeeman splitting of the red cadmium line at 643.8 nm was measured in transverse
    observation with a Lummer--Gehrcke plate in order to determine the charge-to-mass ratio of the
    electron. The electromagnet was calibrated against current at the lamp position and gives
    $|B| = (30.30 I + 13.3)$ mT over
    $5 lt.eq I lt.eq 20$ A, with $abs(B) slash I$ falling by 4.5% across that range as the core
    begins to saturate, and a sweep-direction difference of 2.4 mT. The separation of adjacent
    interference fringes falls monotonically with order across the three intervals measured, from
    $171.6$ µm to $145.8$ µm, a 16% spread that makes the result depend on which fringe carried
    the triplet. Applying each candidate separation in turn identifies that fringe as $n$, the one
    the manual's lower-fringe convention predicts, so $s = 162.2 plus.minus 4.8$ µm applies. At $I = 20$ A, corresponding to $B = 603 plus.minus 5$ mT,
    the outer $sigma$ components were separated by $2 d s = 74.6 plus.minus 2.7$ µm, giving a
    wavelength shift $Delta lambda = 11.1 plus.minus 0.5$ pm, a frequency shift
    $Delta nu = 8.06 plus.minus 0.38$ GHz and
    $e slash m = (1.68 plus.minus 0.08) times 10^11$ C kg#super[−1]. The splitting was then
    measured at four fields between 255 mT and 603 mT and is consistent with proportionality to
    $B$. A fit through the origin over all four fields gives
    $e slash m = (1.77 plus.minus 0.07) times 10^11$ C kg#super[−1], which is $0.1$ standard
    deviations from the CODATA value of $1.758820 times 10^11$ C kg#super[−1] and implies
    $mu_B = (9.3 plus.minus 0.4) times 10^(-24)$ J T#super[−1]. The 0.005 mm with which a
    finite-width fringe can be set on a worn micrometer drive enters the working equation twice
    and carries 97% of the variance.
  ]
]

#v(1em)

// ─────────────────────────────────────────────────────────────────────────────
= Background and Objectives
// ─────────────────────────────────────────────────────────────────────────────

== The Underlying Physics

=== Splitting of the cadmium red line

Zeeman's observation that a spectral line broadens and then resolves into components when the
source is placed in a magnetic field [3] follows from the magnetic moment carried by an atom of
total angular momentum $J$. That moment is quantised along the applied field, so in a field $B$
the degenerate $2J+1$ sublevels separate by

$ Delta E = g_J M_J mu_B B, quad M_J = -J, dots, +J $ <eq:shift>

where $mu_B = e planck slash 2 m$ is the Bohr magneton and $g_J$ the Landé factor. The red
line of cadmium at $lambda = 643.8$ nm arises from the $5^1 D_2 arrow.r 5^1 P_1$ transition [1].
Both terms are singlets, so $S = 0$, $J = L$ and $g_J = 1$ for the upper and lower level alike.
The shifts of @eq:shift are then equal multiples of $mu_B B$ in both terms, and the selection rule
$Delta M_J = 0, plus.minus 1$ allows nine of the fifteen transitions, which the equal shifts
collapse onto just three distinct photon energies. This is the *normal* Zeeman effect, and it is the reason the cadmium red line is
used rather than a line of a multiplet system.

Viewed transversely, that is perpendicular to $bold(B)$, the pattern is a Lorentz triplet. The
central $pi$ component ($Delta M_J = 0$) is unshifted and is linearly polarised parallel to
$bold(B)$; the two outer $sigma$ components ($Delta M_J = plus.minus 1$) are displaced by
$plus.minus Delta nu$ and are linearly polarised perpendicular to $bold(B)$. Viewed
longitudinally, the $pi$ component is absent because a dipole does not radiate along its own
axis, and the two $sigma$ components appear as a doublet with opposite circular polarisations
[1]. A polarisation filter therefore removes the central line in transverse viewing and leaves
the two field-dependent components.

The shift of the $sigma$ components is the Larmor frequency,

$ Delta nu = 1/(4 pi) e/m B. $ <eq:larmor>

=== The Lummer--Gehrcke plate

Resolving @eq:larmor at a field of a few hundred millitesla calls for a resolving power of order
$10^5$. The Lummer--Gehrcke plate provides approximately $5 times 10^5$ [1]. It is a plane-parallel
quartz plate into which light is coupled through a prism so that it strikes the internal faces just
below the critical angle [4]. Reflectivity at grazing incidence is high, so a large number of beams
of slowly decreasing amplitude emerge from both faces and interfere, giving sharp fringes.

Each fringe corresponds to one interference order, and the separation $s$ between adjacent fringes
is the free spectral range of the plate. A component displaced in wavelength by $Delta lambda$ is
displaced across the fringe field by a fraction $d s slash s$ of that range, so

$ Delta lambda = (d s)/s dot lambda^2/(2 d sqrt(n^2 - 1)) $ <eq:lg>

where $d s$ is the displacement of one split component from the position of the unsplit line, $s$
the separation of adjacent fringes at zero field, $d = 4.04$ mm the plate thickness and
$n = 1.4567$ its refractive index [1]. For the red cadmium line these values give a free spectral
range of $lambda^2 slash 2 d sqrt(n^2-1) = 48.43$ pm, so the entire measurement lives inside a
wavelength window narrower than a thousandth of a nanometre.

Because the fringes correspond to successive orders of a plate of fixed thickness, their angular
spacing is not uniform across the field of view. The manual states this explicitly and requires
that $d s$ and $s$ be read on the same triplet [1]. @sec:em shows that this requirement sets
the accuracy of the whole experiment.

=== Combining the two relations

Writing $Delta nu = c Delta lambda slash lambda^2$ and substituting @eq:lg into @eq:larmor gives
the working equation,

$ e/m = (4 pi c)/B dot (d s)/s dot 1/(2 d sqrt(n^2 - 1)). $ <eq:em>

The wavelength cancels. The determination therefore does not depend on knowing $lambda$, and rests
on the plate constants $n$ and $d$, the measured ratio $d s slash s$ and the field $B$. With the
plate constants of @eq:lg, @eq:em reduces to
$e slash m = 4.4018 times 10^11 times (d s slash s) slash B$ in C kg#super[−1] with $B$ in tesla.

== Objectives

1. Calibrate the flux density $B$ at the lamp position against the magnet current $I$ up to 20 A,
   and comment on the form of the calibration.
2. Measure the fringe separation $s$ of the Lummer--Gehrcke plate at zero field and the Zeeman
   splitting $2 d s$ of the triplet at $I = 20$ A.
3. Measure the splitting at lower currents and describe its dependence on the field.
4. Determine $e slash m$ from @eq:em, compare it with the accepted value, and account for the
   difference.

// ─────────────────────────────────────────────────────────────────────────────
= Experimental Setup and Procedure
// ─────────────────────────────────────────────────────────────────────────────

== Apparatus

The arrangement is shown in @fig:setup and its numbered components are listed in @tab:apparatus.
The optical axis runs perpendicular to the field, so the measurement is made in transverse
observation throughout.

Light from the cadmium lamp, which sits between the pole shoes of the electromagnet (7), passes
through a polarisation filter and into the Lummer--Gehrcke plate (8). The interference
fringes are viewed through the telescope and eyepiece (5). The crosshair is moved across the
fringe pattern by a drive knob and its displacement is read from the micrometer gauge (6). The
electromagnet is driven by the DC supply (3), and the lamp is powered separately through the
universal choke (2). The teslameter (1) reads $|B|$ from a tangential Hall probe plugged into its
probe input. The probe
was placed in the lamp position only for the calibration and removed before the lamp was
returned.

#figure(
  grid(columns: (1.30fr, 1.61fr), gutter: 8pt, row-gutter: 3pt,
    align(left, text(size: 10pt, weight: "bold")[(a)]),
    align(left, text(size: 10pt, weight: "bold")[(b)]),
    image("images/labelled_full.jpg", width: 100%),
    image("images/labelled_side.jpg", width: 100%),
  ),
  caption: [
    *The Zeeman apparatus, with components numbered as in @tab:apparatus.* *(a)* View along the
    optical axis from the eyepiece end, showing the instrument stack on the right. *(b)* Side view across the optical axis, showing the coil and pole shoes. 
  ],
) <fig:setup>

#[
#show figure: set block(breakable: true)
#figure(
  align(left, tbl((0.06fr, 0.29fr, 0.65fr),
    text(weight: "bold")[No.], text(weight: "bold")[Component],
    text(weight: "bold")[Role and specification],

    [1], [Teslameter],
    [Reads $|B|$ in mT in the direct-field mode. Used with a
     tangential Hall probe in the lamp position for the calibration of @sec:cal.],

    [2], [Cadmium lamp supply],
    [Universal choke for spectral lamps, connected to the lamp by the orange lead. The lamp was
     allowed 5 minutes to reach full intensity [1].],

    [3], [Electromagnet supply],
    [Stabilised DC supply with voltage and current displays. Set the coil current $I$ between 5 A
     and 20 A. No significant fluctuation of the current was observed.],

    [4], [Support stand],
    [Stand with clamp. Used to hold the tangential hall probe between the 
    magnetic poles to read $|B|$],

    [5], [Telescope and eyepiece],
    [Focused by sliding the tube and turning the eyepiece until the graticule and the fringes are
     both sharp. The crosshair is set on a fringe by eye, which fixes the setting uncertainty of
     @sec:unc.],

    [6], [Digital micrometer gauge],
    [Mounted with its probe tip facing downwards. Reads the crosshair displacement in millimetres
     to the nearest micrometre. Advanced by a drive knob that grinds against the metal of the
     stage, the second source of the setting uncertainty of @sec:unc.],

    [7], [Electromagnet],
    [Two coils on an iron yoke with tapered pole shoes, firmly screwed on before the field is
     switched on [1]. Gives 603 mT at 20 A in the setup used for the optical
     measurements.],

    [8], [Lummer--Gehrcke plate],
    [Quartz, thickness $d = 4.04$ mm, refractive index $n = 1.4567$, resolving power
     $approx 5 times 10^5$ [1]. Its free spectral range at 643.8 nm is 48.43 pm.],
  )),
  caption: [Principal components of the experimental setup, numbered as in @fig:setup.],
) <tab:apparatus>
]

#v(0.4em)

== Procedure

The general procedure followed the lab manual [1]. Only the settings used and the deliberate
deviations are recorded here.

*Field calibration.* The lamp was removed and the tangential probe placed in its position. Pairs
of $I$ and $|B|$ were recorded on an increasing sweep to 20 A and again on a decreasing sweep back
to 5 A, so that any hysteresis would show. 

*Fringe separation.* With the field off, the crosshair was set on a fringe, the micrometer zeroed,
and the crosshair advanced to the next fringe. The manual pairs an interval with its *lower*
fringe, so the interval $n arrow.r n+1$ supplies the separation to be used with a splitting
measured on fringe $n$ [1]. Three adjacent intervals were measured with five readings each,
$n-1 arrow.r n$, $n arrow.r n+1$ and $n+1 arrow.r n+2$, rather than the single interval the manual
requires. The splitting was measured on the fringe identified as $n$, and the two flanking
intervals were recorded deliberately so that a misidentification of that fringe by one order in
either direction would still be covered by data. @sec:em uses the three sets to test which
fringe the splitting was in fact measured on.

*Splitting.* The polarisation filter was rotated to extinguish the central component. The
crosshair was set on the lower $sigma$ component, the micrometer zeroed, and the crosshair
advanced to the upper $sigma$ component, so that each reading is the full separation $2 d s$.
Five readings were taken at each of $I = 20, 16, 12$ and $8$ A. The four currents replace the
qualitative observation called for in step 8 of the manual with a quantitative sweep.

// ─────────────────────────────────────────────────────────────────────────────
= Results
// ─────────────────────────────────────────────────────────────────────────────

== Uncertainty Analysis <sec:unc>

Every result below is quoted with the uncertainty built here. @eq:em is a pure product of powers,
$e slash m prop (d s) s^(-1) B^(-1) d^(-1) (n^2-1)^(-1 slash 2)$, so relative uncertainties add in
quadrature with no partial derivatives to evaluate:

$ (u(e slash m))/(e slash m) = sqrt( ((u(d s))/(d s))^2 + ((u(s))/s)^2 + ((u(B))/B)^2
  + ((u(d))/d)^2 + (n/(n^2-1))^2 u(n)^2 ). $ <eq:prop>

The wavelength carries no uncertainty because it cancels from @eq:em, and $c$ is exact by
definition of the metre. Three measured inputs enter.

*Micrometer readings, $u = 0.005$ mm per setting.* This is the limiting term. The drive knob grinds
against the metal of the stage and has worn shallow grooves into it, so the crosshair does not
advance smoothly, and the fringes retain a visible thickness at the best focus the eyepiece allows. Five measurements were made at every
point, so the mean carries $0.005 slash sqrt(5) = 0.0022$ mm, and this is the value used, added in
quadrature to the standard error of the repeats. The repeats already contain the random part of the
setting scatter, so the sum counts that part twice and is conservative. For the splitting the
recorded quantity is $2 d s$, so the term enters $d s$ as 0.0011 mm.

*Field, $u(B) = 5$ mT.* The dominant contribution is not supply instability, which was visibly
small, but the fact that $B$ and $d s$ were never measured at the same time. The Hall probe
occupied the lamp position during the calibration. The lamp and the probe were likely not seated identically in a tapered gap where the field
varies with position. The bound also absorbs the sweep-direction difference and the display scatter
reported in @sec:cal. At 603 mT it is 0.83%.

*Plate constants.* Taking the last quoted digit of $d = 4.04$ mm as the bound gives 0.12%. For
$n = 1.4567$ the sensitivity factor $n slash (n^2-1) = 1.30$ turns a bound of $5 times 10^(-5)$
into 0.007%. Both are negligible, and @tab:budget records them only to show that they are.

#figure(
  tbl((0.30fr, 0.25fr, 0.14fr, 0.17fr, 0.14fr),
    text(weight: "bold")[Source], text(weight: "bold")[Value and bound],
    text(weight: "bold")[Relative], text(weight: "bold")[Share of \ variance],
    text(weight: "bold")[Type],
    [$d s$, reading plus repeats], [$37.3 plus.minus 2.6$ µm], [3.66%], [59%], [B, A],
    [$s$, reading plus repeats], [$162.2 plus.minus 4.8$ µm], [2.97%], [38%], [B, A],
    [$B$, probe placement], [$603 plus.minus 5$ mT], [0.83%], [3.0%], [B],
    [$d$, plate thickness], [$4.04 plus.minus 0.005$ mm], [0.12%], [$< 0.1%$], [B],
    [$n$, refractive index], [$1.4567 plus.minus 0.00005$], [0.007%], [$< 0.1%$], [B],
    [*Total at 20 A*], [], [*4.8%*], [*100%*], [],
    [*Total, four-field fit*], [], [*4.0%*], [*100%*], [],
  ),
  caption: [Uncertainty budget for $e slash m$. Relative contributions are evaluated at
    $B = 603$ mT and combined through @eq:prop. Type A terms come from the scatter of the five
    repeats, type B from the stated instrumental bounds. The four-field total is smaller because
    the independent part of the $d s$ term averages over four measurements while the $s$ and $B$
    terms, which are common to all four, do not. It is built in the paragraph below.],
) <tab:budget>

#v(0.4em)

The two micrometer terms carry 97% of the variance between them, so they set the accuracy of the
experiment. The field term is small by comparison, and even doubling its bound would raise the
total from 4.8% to 5.0%.

*The four-field total.* A fit over all four fields is not a fifth independent measurement, so
@eq:prop cannot be applied to it directly. Its uncertainty is built instead by separating the one
term that averages down from the three that do not. The four measurements of $d s$ are
independent, so they reach the through-origin slope $k = sum B_i d s_i slash sum B_i^2$ through

$ u(k) = sqrt(sum_i B_i^2 u(d s_i)^2) / (sum_i B_i^2), $

which is 2.41% of $k$. The probe placement is one error common to every field rather than four
separate ones, so its effect is found by shifting all four fields together by $plus.minus 5$ mT and
refitting, which moves $k$ by 1.03%. The fringe separation and the plate constants are pure scale
factors on $e slash m = (4 pi c slash 2 d sqrt(n^2-1)) k slash s$ and enter at face value.
Combining 2.41%, 1.03%, 2.97% and 0.12% in quadrature gives 4.0%. Only the first of those improves
with more fields, which is why four fields buy so little, and the balance shifts so that $s$ now
carries 56% of the variance against 37% for $d s$.

== Calibration of the Magnetic Field <sec:cal>

=== Results

The calibration was carried out on one setup before moving to the second setup, on which every
optical measurement reported here was made. Sixty readings were taken in total, thirty on each,
split evenly between increasing and decreasing sweeps. The teslameter reported a negative sign
throughout, reflecting the probe orientation. Magnitudes are used here. @fig:cal shows both
calibrations and @tab:cal summarises the straight-line fits. Working fields were taken by local
interpolation between the measured points of the second calibration rather than from the fitted
line.

#figure(
  image("figures/calibration.png", width: 100%),
  caption: [
    *Calibration of the electromagnet at the lamp position.* *(a)* Flux density against magnet
    current for both setups, each swept up and down, 15 points per sweep. The second setup, on
    which the optical measurements were made, delivers 30.3 mT/A against 26.8 mT/A for the first.
    Stars mark the four fields at which the splitting was measured. *(b)* The same data as $abs(B) slash I$, which would be flat for a proportional magnet.
    It falls by 4.5% across the range, almost all of it above 15 A, showing the onset of core
    saturation.
  ],
) <fig:cal>

#v(0.6em)

#figure(
  [#set par(justify: false)
  #tbl((0.30fr, 0.155fr, 0.155fr, 0.21fr, 0.18fr),
    text(weight: "bold")[Calibration], text(weight: "bold")[Slope \ (mT/A)],
    text(weight: "bold")[Intercept \ (mT)], text(weight: "bold")[RMS residual \ (mT)],
    text(weight: "bold")[$|B|$ at 20 A \ (mT)],
    [First setup, $I$ up], [26.74], [$+6.3$], [3.6], [533],
    [First setup, $I$ down], [26.90], [$+7.0$], [3.2], [536],
    [*Second setup, $I$ up*], [*30.19*], [$bold(+13.5)$], [*5.8*], [*603*],
    [*Second setup, $I$ down*], [*30.42*], [$bold(+13.0)$], [*6.8*], [*603*],
  )],
  caption: [
    Straight-line fits to the two field calibrations, 15 points per sweep, where $I$ up and
    $I$ down are the increasing and decreasing sweeps. The second setup, in bold, is the one on which every optical measurement was made. The fits are
    given to describe the magnets. The working fields come from local interpolation between the
    measured points.],
) <tab:cal>

#v(0.4em)



The magnet delivers $(30.30 I + 13.3)$ mT at the lamp position in the setup used, rising
to $603$ mT at 20 A. The relation is proportional to within 4.5% over the working range, with the
departure concentrated above 15 A where the core begins to saturate, and hysteresis contributes
0.4% or less.

== Fringe Separation and Zeeman Splitting <sec:split>

=== Results

The three adjacent fringe intervals measured at zero field are given in @tab:s, and the splittings
at the four currents in @tab:ds.

#figure(
  tbl((0.26fr, 0.17fr, 0.15fr, 0.14fr, 0.14fr, 0.14fr),
    text(weight: "bold")[Interval], text(weight: "bold")[Serves fringe],
    text(weight: "bold")[Mean \ (µm)], text(weight: "bold")[SD \ (µm)],
    text(weight: "bold")[SEM \ (µm)], text(weight: "bold")[$u(s)$ \ (µm)],
    [$n-1 arrow.r n$],   [$n-1$], [171.6], [6.3], [2.8], [3.6],
    [*$bold(n arrow.r n+1)$*], [*$bold(n)$*], [*162.2*], [*9.5*], [*4.3*], [*4.8*],
    [$n+1 arrow.r n+2$], [$n+1$], [145.8], [1.8], [0.8], [2.4],
  ),
  caption: [Separation $s$ of adjacent interference fringes at $B = 0$, five readings each. 
    The three intervals fall monotonically with order and differ by 25.8 µm, 16% of the mean.
    The SEM is the standard error of the mean, $sigma slash sqrt(5)$, and
    $u(s)$ combines it with the 0.005 mm reading uncertainty of @sec:unc.],
) <tab:s>

#v(0.4em)

#figure(
  tbl((0.13fr, 0.15fr, 0.18fr, 0.16fr, 0.19fr, 0.19fr),
    text(weight: "bold")[$I$ (A)], text(weight: "bold")[$B$ (mT)],
    text(weight: "bold")[$2 d s$ (µm)], text(weight: "bold")[SD (µm)],
    text(weight: "bold")[$d s$ (µm)], text(weight: "bold")[$d s slash B$ (µm/T)],
    [20], [$603 plus.minus 5$], [74.6], [3.5], [$37.3 plus.minus 1.4$], [61.9],
    [16], [$504 plus.minus 5$], [64.6], [2.9], [$32.3 plus.minus 1.3$], [64.1],
    [12], [$381 plus.minus 5$], [53.2], [3.6], [$26.6 plus.minus 1.4$], [69.8],
    [8],  [$255 plus.minus 5$], [38.8], [8.2], [$19.4 plus.minus 2.2$], [76.2],
  ),
  caption: [Measured separation $2 d s$ of the two outer $sigma$ components, five readings at each
    current. $B$ is the mean of the two sweeps of the second calibration. The uncertainty on $d s$
    combines the standard error of the five readings with half the 0.005 mm reading uncertainty of
    @sec:unc, since the recorded quantity is $2 d s$.],
) <tab:ds>

#v(0.4em)



At $B = 603$ mT the two $sigma$ components are separated by $74.6 plus.minus 2.7$ µm. The fringe
separation varies by 16% across three adjacent intervals, so the result depends on which fringe
carried the triplet, and that identification is made in @sec:em.

== Determination of $e slash m$ <sec:em>

=== Results

Each candidate fringe separation of @tab:s was carried through @eq:em independently, both at the
single field the manual prescribes and through a fit over all four fields. @tab:fringe collects
the result. The adopted interval is $n arrow.r n+1$, for the reason given in @sec:disc(c), and
@tab:em gives the per-field quantities that follow from it. @fig:split shows the splitting against
the field and the value of $e slash m$ returned by each field separately.

#figure(
  tbl((0.19fr, 0.10fr, 0.11fr, 0.19fr, 0.10fr, 0.20fr, 0.11fr),
    text(weight: "bold")[Interval], text(weight: "bold")[Fringe],
    text(weight: "bold")[$s$ (µm)],
    text(weight: "bold")[$e slash m$ at 20 A], text(weight: "bold")[Dev.],
    text(weight: "bold")[$e slash m$, four fields], text(weight: "bold")[Dev.],
    [$n-1 arrow.r n$], [$n-1$], [171.6], [$1.59 plus.minus 0.07$], [$-2.5 sigma$],
      [$1.67 plus.minus 0.06$], [$-1.6 sigma$],
    [*$bold(n arrow.r n+1)$*], [*$bold(n)$*], [*162.2*], [*$bold(1.68 plus.minus 0.08)$*],
      [$bold(-1.0 sigma)$], [*$bold(1.77 plus.minus 0.07)$*], [$bold(+0.1 sigma)$],
    [$n+1 arrow.r n+2$], [$n+1$], [145.8], [$1.87 plus.minus 0.08$], [$+1.4 sigma$],
      [$1.96 plus.minus 0.06$], [$+3.4 sigma$],
  ),
  caption: [Identification of the fringe on which the splitting was measured. Each row applies one
    candidate separation from @tab:s to the same splitting data. Both $e slash m$ columns are in
    units of $10^11$ C kg#super[−1], and deviations are from the CODATA value
    $1.758820 times 10^11$ C kg#super[−1] [2] in units of the quoted uncertainty.
   The fringe the manual's convention predicts, $n$, is the closest on both
    estimators.],
) <tab:fringe>

#v(0.4em)

#figure(
  tbl((0.11fr, 0.13fr, 0.12fr, 0.14fr, 0.16fr, 0.21fr, 0.13fr),
    text(weight: "bold")[$B$ (mT)], text(weight: "bold")[$d s slash s$],
    text(weight: "bold")[$Delta lambda$ (pm)], text(weight: "bold")[$Delta nu$ (GHz)],
    text(weight: "bold")[$mu_B B slash h$ \ (GHz)],
    text(weight: "bold")[$e slash m$ \ ($10^11$ C/kg)], text(weight: "bold")[Dev.],
    [*603*], [*0.2300*], [*11.14*], [*8.055*], [*8.440*], [*$1.68 plus.minus 0.08$*], [$bold(-1.0 sigma)$],
    [504], [0.1991], [9.64], [6.975], [7.056], [$1.74 plus.minus 0.09$], [$-0.2 sigma$],
    [381], [0.1640], [7.94], [5.744], [5.333], [$1.90 plus.minus 0.12$], [$+1.2 sigma$],
    [255], [0.1196], [5.79], [4.190], [3.563], [$2.07 plus.minus 0.24$], [$+1.3 sigma$],
  ),
  caption: [Wavelength shift, frequency shift and $e slash m$ at each field, using the adopted
    $s = 162.2$ µm for fringe $n$. The fifth column is the frequency shift @eq:larmor predicts from
    the accepted constants, for comparison with the fourth. Deviations are from the CODATA value
    in units of the quoted uncertainty. The 20 A row in bold is the single-field determination
    prescribed by the manual.],
) <tab:em>

#v(0.6em)

#figure(
  image("figures/splitting.png", width: 100%),
  caption: [
    *Zeeman splitting of the cadmium red line against applied field, five readings per point.*
    *(a)* The half-splitting $d s$ is consistent with proportionality to $B$, with $chi^2 = 5.6$ on
    three degrees of freedom for a line through the origin. Allowing a free intercept returns
    $7.1 plus.minus 3.1$ µm at zero field, $2.3 sigma$. Error bars combine the repeat scatter with the
    0.005 mm reading uncertainty. *(b)* $e slash m$ from each field separately with the adopted
    fringe-$n$ separation, every point within $1.3 sigma$ of the accepted value. The grey curves
    show where the points would lie on the neighbouring orders.],
) <fig:split>

#v(0.4em)



The red cadmium line splits into a Lorentz triplet whose $sigma$ components move linearly with the
applied field. The splitting was measured on fringe $n$, so $s = 162.2 plus.minus 4.8$ µm applies. The charge-to-mass ratio of
the electron is $(1.77 plus.minus 0.07) times 10^11$ C kg#super[−1] from the four-field fit and
$(1.68 plus.minus 0.08) times 10^11$ C kg#super[−1] from the single field the manual prescribes,
0.4% and 4.6% from the accepted value. The uncertainty is dominated by the 0.005 mm micrometer
reading uncertainty.

// ─────────────────────────────────────────────────────────────────────────────
= Discussion
// ─────────────────────────────────────────────────────────────────────────────

== Summary of Results

@tab:summary collects every measured and derived quantity with the uncertainties built in
@sec:unc.

#figure(
  tbl((0.38fr, 0.16fr, 0.16fr, 0.13fr, 0.17fr),
    text(weight: "bold")[Quantity (unit)], text(weight: "bold")[Measured],
    text(weight: "bold")[Literature], text(weight: "bold")[Disc.],
    text(weight: "bold")[Source],
    [Field at $I = 20$ A (mT)], [$603 plus.minus 5$], [#text(fill: luma(110))[n/a]], [#text(fill: luma(110))[--]], [@tab:cal],
    [Splitting $2 d s$ at 603 mT (µm)], [$74.6 plus.minus 2.7$], [#text(fill: luma(110))[n/a]], [#text(fill: luma(110))[--]], [@tab:ds],
    [Fringe separation $s$, fringe $n$ (µm)], [$162.2 plus.minus 4.8$], [#text(fill: luma(110))[n/a]], [#text(fill: luma(110))[--]], [@tab:s],
    [$Delta lambda$ at 603 mT (pm)], [$11.1 plus.minus 0.5$], [11.67], [4.6%], [@tab:em],
    [$Delta nu$ at 603 mT (GHz)], [$8.06 plus.minus 0.38$], [8.440], [4.6%], [@tab:em],
    [*$bold(e slash m)$, four fields ($bold(10^11)$ C/kg)*], [*$bold(1.77 plus.minus 0.07)$*], [1.758820], [*0.4%*], [@tab:em],
    [$e slash m$ at 20 A ($10^11$ C/kg)], [$1.68 plus.minus 0.08$], [1.758820], [4.6%], [@tab:em],
    
    [$mu_B$ implied ($10^(-24)$ J/T)], [$9.3 plus.minus 0.4$], [9.274010], [0.4%], [@tab:em],
    [$m$ implied with $e$ fixed ($10^(-31)$ kg)], [$9.1 plus.minus 0.4$], [9.109384], [0.4%], [@tab:em],
  ),
  caption: [Summary of measured and derived quantities. Literature values from CODATA 2022 [2].
    The adopted result, in bold, is the four-field through-origin fit with the fringe-$n$
    separation. Uncertainties are built in @sec:unc.],
) <tab:summary>

#v(0.4em)

== Discussion <sec:disc>

*(a) The accuracy rests on one ratio of two micrometer readings.* @eq:em turns the whole
measurement into a single dimensionless ratio, $d s slash s$, scaled by constants that are either
defined or supplied by the manufacturer. The field enters linearly and was calibrated to better
than 1%. The plate constants contribute 0.12%. The wavelength cancels. That ratio
therefore accounts for 97% of the variance and for the residual trend of point (e).

*(b) The magnet is proportional to within a few per cent, and the departure is core saturation.*
A single straight line reproduces the calibration of the setup used with an RMS residual of 6.3 mT
on fields of 161 mT to 603 mT, so a linear description holds.
@fig:cal(b) plots $abs(B) slash I$, which would be flat for a strictly proportional magnet, and it
falls from 31.6 mT/A at 5.1 A to 30.2 mT/A at 20 A. The incremental slope drops from 31.4 mT/A
below 10 A to 26.3 mT/A above 15 A, which is the onset of saturation in the iron core as the
domains align, and it is why the fitted line needs a spurious $+13$ mT intercept to accommodate the
curvature. That intercept is an artefact of forcing a straight line onto curved data and carries no
physical meaning, which is why the working fields are read by interpolating between the measured
calibration points instead. Hysteresis is smaller. The decreasing sweep exceeds the increasing one
by $2.4 plus.minus 2.5$ mT, which is 0.4% of the working field and below the scatter of the
teslameter display, so the mean of the two sweeps is used with no correction. 

*(c) The plate is not equidistant, so the fringe had to be identified from the splitting data.*
The three intervals of @tab:s fall monotonically with order, from 171.6 µm through 162.2 µm to
145.8 µm. The spread of 25.8 µm is 16% of the mean and is a geometric property of the plate.
Carrying each candidate through @eq:em separates them, as @tab:fringe shows. Fringe $n$ lands
within $0.1 sigma$ of the accepted value on the four-field fit and $1.0 sigma$ on the single field,
and it is the fringe the manual's lower-fringe convention predicts for the interval recorded first.
Fringe $n+1$ is excluded at $3.4 sigma$ and fringe $n-1$ is disfavoured at $1.6 sigma$. An
active effort was made to perform measurements only on the nth fringe. $n$ and $n-1$ are
separated by only $1.1 sigma$ of their combined uncertainty, so $n-1$ cannot be excluded. Had
the splitting been measured on it, the result would be 5.5% lower.

*(d) The splitting is proportional to the field, and the four-field fit is adopted.* Reducing the
current from 20 A to 8 A reduced the splitting monotonically with the triplet resolved throughout,
as @eq:larmor requires. The through-origin model returns $chi^2 = 5.6$ on three degrees of freedom
against the uncertainties of @tab:ds, or $p = 0.13$. The fit gives $(1.77 plus.minus 0.07) times 10^11$ C kg#super[−1] and the
single field the manual prescribes gives $(1.68 plus.minus 0.08) times 10^11$ C kg#super[−1], two
estimators that differ by $0.8 sigma$ of their combined uncertainty. The fit is adopted because it
uses all four fields and is the less sensitive of the two to the reading term that dominates the
budget. 

*(e) The splitting does not quite extrapolate to zero, and the shape of the discrepancy identifies
it as a reading bias.* @tab:ds shows $d s slash B$ rising steadily from 61.9 µm/T at 603 mT to
76.2 µm/T at 255 mT. Allowing the fitted line a free intercept puts it at
$7.1 plus.minus 3.1$ µm instead of zero, which is $2.3 sigma$.

The way the four points move identifies the cause. A wrong value of $s$, of the plate
constants or of the field would multiply @eq:em by a single factor, so every row of @tab:em would
shift by the same percentage. Instead the rows shift as $1 slash B$, which is the signature of a
constant length added to every splitting. In the recorded $2 d s$ that constant is 14 µm, almost
three times the bound on one setting, and a consistent misjudgement of where the centre of a thick
line lies would produce exactly it.

How large the effect looks depends on which uncertainty is used. Weighted by the repeat scatter
alone the intercept is $7.5 plus.minus 2.1$ µm, or $3.6 sigma$, and the trend appears established.
The repeats, however, only measure how reproducibly the crosshair returns to the same judgement,
not how far that judgement sits from the true centre. Including the reading bound of @sec:unc
leaves the intercept almost unchanged and widens its error to $3.1$ µm, so the significance falls
to $2.3 sigma$. Correcting for it is not possible here, because over a field range of only a
factor 2.4 the slope and intercept are 97% anticorrelated, so the bias is bounded rather than
measured.



*(f) The readings become noisier as the two components close up, and that sets the practical limit
at the weak-field end.* The standard deviation of the five readings stays near 3 µm at the three
highest fields, at 3.5, 2.9 and 3.6 µm, and then jumps to 8.2 µm at 8 A. The relative scatter
accordingly rises from 4.7% to 21%. The absolute scatter more than doubles, so this is not a
fixed error dividing into a smaller splitting. It reflects what was seen at the eyepiece. As the gap between the two $sigma$ components narrows, their edges become harder to tell
apart and each setting becomes a cruder judgement. The 8 A set holds one reading of 26 µm against
a mean of 38.8 µm, the only obvious outlier in the data and the kind of gross misjudgement that
description predicts. It was kept because four points are too few to justify rejecting one. 

This practical limit arrives well before the optical one. The plate resolves 1.29 pm, which is
4.3 µm on the micrometer scale, and the Doppler width of the line adds about 1.07 pm at a lamp
temperature of order 600 K, giving a combined width near 5.6 µm. Even at 8 A the two components
are 38.8 µm apart, about seven of those widths, and they would not merge until roughly 43 mT. Human error becomes the constraint before the instrument does, which is why the sweep stopped at 8 A
rather than being pushed lower. At the strong-field end the limit is the free spectral range. The
74.6 µm measured at 603 mT is 46% of the 162.2 µm fringe spacing, so the $sigma$ components of
adjacent orders would meet at about 1.25 T, a field this magnet cannot reach.



== Suggested Improvements

Every worthwhile improvement attacks the 0.005 mm reading uncertainty, since it carries 97% of the
variance. Photographing the fringe field and fitting the line profiles would remove both of its
causes at once, because a fitted centroid is not sensitive to the thickness of a line and a camera
does not need the drive screw to run smoothly. Failing that, servicing the worn stage would address
the grooves directly, and approaching every setting from the same direction would at least make the
residual bias common to $d s$ and $s$, where it partly cancels in their ratio.

Clamping the probe in a contraption that reproduces the lamp position, or leaving a probe in the gap
while the lamp runs, would turn the 5 mT placement bound into a genuine instrument uncertainty.
Extending the sweep below 100 mT with more than four points would break the 97% correlation between
slope and intercept that currently prevents the reading bias of point (e) from being measured
instead of bounded.

// ─────────────────────────────────────────────────────────────────────────────
= Conclusion
// ─────────────────────────────────────────────────────────────────────────────

The experimental objectives were achieved. The electromagnet delivers $(30.30 I + 13.3)$ mT at the
lamp position and departs from proportionality by 4.5% over the working range as the core begins
to saturate. The red cadmium line splits into a symmetric Lorentz triplet in transverse
observation, and the separation of the two $sigma$ components grows in proportion to the field,
from $38.8$ µm at 255 mT to $74.6$ µm at 603 mT.
The charge-to-mass ratio of the electron is $(1.77 plus.minus 0.07) times 10^11$ C kg#super[−1]
from the four-field fit, 0.4% from the accepted value, and
$(1.68 plus.minus 0.08) times 10^11$ C kg#super[−1] from the single field the manual prescribes.

As predicted in Section 1.1, the determination is independent of the wavelength of the line and
rests instead on a ratio of two micrometer readings. That is where its whole uncertainty comes
from. The 0.005 mm with which a finite-width fringe can be set on a worn drive enters @eq:em
twice and carries 97% of the variance, and it is also what made the fringe identification
necessary, since neighbouring orders of this plate differ by only 9 to 16 µm. Measuring the splitting
at four fields rather than one was what allowed that identification to be made. 

#pagebreak()

// ─────────────────────────────────────────────────────────────────────────────
= References
// ─────────────────────────────────────────────────────────────────────────────

#set par(hanging-indent: 1.5em)

#ref-entry(1)[
  PC3193 Teaching Team. (2019). _Zeeman Effect_ (Lab Manual, rev. 2019). National University of
  Singapore.
]

#ref-entry(2)[
  Mohr, P. J., Newell, D. B., Taylor, B. N., & Tiesinga, E. (2025). CODATA recommended values of
  the fundamental physical constants: 2022. _Journal of Physical and Chemical Reference Data_,
  54(3), 033105. Values used: electron charge-to-mass quotient
  $1.758 space 820 space 008 space 38(55) times 10^11$ C kg#super[−1], Bohr magneton
  $9.274 space 010 space 0657(29) times 10^(-24)$ J T#super[−1], electron mass
  $9.109 space 383 space 7139(28) times 10^(-31)$ kg. Retrieved from
  https://physics.nist.gov/cuu/Constants/
]

#ref-entry(3)[
  Zeeman, P. (1897). On the influence of magnetism on the nature of the light emitted by a
  substance. _Philosophical Magazine_ (Series 5), 43(262), 226--239.
]

#ref-entry(4)[
  Lummer, O., & Gehrcke, E. (1903). Über die Anwendung der Interferenzen an planparallelen Platten
  zur Analyse feinster Spektrallinien. _Annalen der Physik_, 315(3), 457--477.
]

#set par(hanging-indent: 0em)

// ─────────────────────────────────────────────────────────────────────────────
= AI Usage Declaration
// ─────────────────────────────────────────────────────────────────────────────

I declare that I have used AI in the preparation of this assignment. Claude (Anthropic) was used
to write the Python scripts that read the recorded spreadsheet and to help with debugging whenever analysis code failed to compile. 
Claude was also used to generate the Typst template used to typeset this report. It was
also used for troubleshooting when the typesetting failed. The experimental measurements, the
uncertainty bounds assigned, all the discussion, the physical interpretation and conclusions are my own.
