#set document(title: "Magnetostriction with the Michelson Interferometer", author: "Soham Bhar")

#set page(
  paper: "a4",
  margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
  numbering: "1",
)

#set text(font: "New Computer Modern", size: 12pt)
#set par(justify: true, leading: 0.8em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: "Equation")

// ---- COLOUR PALETTE ------------------------------------------------------
#let C-toc-title    = rgb("#0f766e")
#let C-toc-entry    = rgb("#115e59")
#let C-abs-bg       = rgb("#f0fdfa")
#let C-abs-border   = rgb("#0f766e")
#let C-tbl-header   = luma(210)
#let C-tbl-stripe   = luma(245)

#show figure.where(kind: table): set figure.caption(position: bottom)
#show figure.caption: set text(size: 10pt)

#let tbl(cols, label-col: false, ..cells) = align(center, table(
  columns: cols, stroke: 0.5pt, inset: 5pt,
  align: (col, row) => if label-col and col == 0 { left + horizon } else { center + horizon },
  fill: (col, row) => if row == 0 { C-tbl-header }
                      else if calc.odd(row) { C-tbl-stripe } else { white },
  ..cells,
))

// ==========================================================================

#align(center)[
  #v(0.5em)
  #text(size: 24pt, weight: "bold")[MAGNETOSTRICTION WITH THE\ MICHELSON INTERFEROMETER]
  #v(0.4em)
  #text(size: 18pt)[PC3193: Experimental Physics]
  #v(0.3em)
  #text(size: 16pt)[Soham Bhar #h(1em) Student ID:]
  #v(0.3em)
  #text(size: 16pt)[3 November 2026]
  #v(0.8em)
  #line(length: 100%, stroke: 0.8pt)
]
#v(1.0em)

#show outline.entry: it => text(size: 12pt, weight: "bold", fill: C-toc-entry)[#it]
#align(center)[
  #outline(
    title: [#text(size: 18pt, weight: "bold", fill: C-toc-title)[Contents] #v(0.8em)],
    indent: 1.5em, depth: 2,
  )
]
#v(1.0em)

#rect(width: 100%, inset: 11pt, radius: 4pt,
      fill: C-abs-bg, stroke: 0.5pt + C-abs-border)[
  #align(center)[#text(weight: "bold", size: 14pt)[Abstract]]
  #v(0.3em)
  #text(size: 11pt)[
  A Michelson interferometer was assembled from separate optical components and used to measure the
  longitudinal magnetostriction of an iron rod and a nickel rod, with a copper rod as a
  non-ferromagnetic blank. One fringe change corresponds to a mirror displacement of $lambda slash 2
  = 316.4$ nm and, on the 0.150 m rod, to a strain of $2.109 times 10^(-6)$. The sense of the ring
  motion was watched at every reading. The iron rings contracted below 1.2 A and expanded above it,
  the nickel rings contracted throughout, and the copper rings expanded as the coil heated. Reading
  ring counts to $plus.minus 0.5$, iron gave $8.00 plus.minus 0.71$ fringes of net expansion at
  3.64 A, $H_m = (5.68 plus.minus 0.01) times 10^4$ A m#super[-1], and nickel $7.00 plus.minus 0.50$
  fringes of contraction at 3.95 A, $(6.17 plus.minus 0.01) times 10^4$ A m#super[-1]. These are
  $|Delta l| = 2.53 plus.minus 0.22$ µm and $2.21 plus.minus 0.16$ µm, that is $Delta l \/ l = +(16.87
  plus.minus 1.49) times 10^(-6)$ and $-(14.77 plus.minus 1.05) times 10^(-6)$. The copper blank gave
  $3.00 plus.minus 0.71$ fringes of expansion and none at all below 0.82 A, alongside a free running
  drift of 1.9 fringes per minute at a constant 3.8 A, which identifies it as thermal. These
  uncorrected values are the ones adopted. Against them nickel sits 56% below its accepted
  $|lambda_s| = 33.3 times 10^(-6)$ and iron 2.8 standard deviations below $lambda_100 = +21 times
  10^(-6)$, implying magnetised fractions of 0.44 and 0.80 of the rod. Subtracting the blank at
  every reading instead gives $Delta l \/ l = +(10.55 plus.minus 2.11) times 10^(-6)$ for iron and
  $-(21.09 plus.minus 1.83) times 10^(-6)$ for nickel, which removes a spurious plateau from the
  nickel run and brings the two rods into agreement with each other. Those values are reported
  alongside but not adopted, since the correction transfers one rod's drift to another. A Hall
  probe traverse of the empty coil shows the field falling by a factor of 4.7 over the length the
  rod occupies, so the manual's uniform field assumption fails and the strain quoted per 0.150 m
  understates the local one. Three earlier runs were discarded and are reported in Appendix A.
  ]
]


= Background and Objectives

== The underlying physics <sec:physics>

*Interference in the Michelson arrangement.* Two waves of equal frequency $omega$, amplitudes $a_1$
and $a_2$ and phases $alpha_1$ and $alpha_2$ superimpose to a single wave of amplitude

$ A^2 = a_1^2 + a_2^2 + 2 a_1 a_2 cos delta, quad delta = alpha_1 - alpha_2. $ <eq:amp>

A half silvered plate splits the beam into two partial beams, which are returned by two mirrors and
recombined behind the plate. Following the designations of @ref-manual, replacing the real mirror M4
by its virtual image M4' leaves two recombining beams that come from virtual sources separated by
$d$, and the path difference at angle $theta$ to the axis gives

$ delta = (2 pi) / lambda dot 2 d cos theta. $ <eq:phase>

Setting $a_1 = a_2 = a$ in @eq:amp gives the intensity distribution $I approx A^2 = 4 a^2 cos^2
(delta slash 2)$, so @eq:phase puts maxima at $2 d cos theta = m lambda$ for integer $m$, which is a
set of circular fringes of fixed $theta$ for each order $m$. The central order is $m_0 = 2 d slash
lambda$. Reducing $d$ by $lambda slash 2$ lowers $m_0$ by one, and one ring collapses into the
centre of the pattern. A measured number of fringe changes $n$ therefore reads out a mirror
displacement directly:

$ Delta l = n lambda / 2. $ <eq:dl>

*Magnetostriction.* A ferromagnet magnetised along an axis changes length along that axis. The
origin is the spin orbit coupling. The exchange field fixes the spin direction, the orbital moments
are dragged with it, and the resulting change in the overlap of the anisotropic $d$ electron clouds
of neighbouring atoms changes the equilibrium interatomic spacing @ref-dapino. An unmagnetised
specimen is divided into Weiss domains whose moments are distributed over the easy crystal axes, so
the strains cancel externally. An applied field repopulates those domains towards the easy axis
closest to the field direction and then rotates the moments, and the cancellation is lost. The
relative length change $lambda = Delta l slash l$ grows with magnetisation and saturates at
$lambda_s$ when $M = M_s$. Typical magnitudes are $10^(-8)$ to $10^(-4)$ @ref-manual.

For cubic crystals the strain is set by two constants, $lambda_100$ and $lambda_111$, and for a
randomly oriented polycrystal $lambda_s = (2 slash 5) lambda_100 + (3 slash 5) lambda_111$
@ref-dapino. The two materials measured here sit at opposite extremes of that average. Nickel has
$lambda_100 = -46 times 10^(-6)$ and $lambda_111 = -24 times 10^(-6)$ @ref-ni, both negative, so it
contracts at every field and the average is large. Iron has $lambda_100 = +21 times 10^(-6)$ and
$lambda_111 = -21 times 10^(-6)$, equal in magnitude and opposite in sign, so the average nearly
cancels and the expected net strain changes sign as the field is raised. It should be positive at
low field, where domain repopulation into the easy $chevron.l 100 chevron.r$ axes makes $lambda_100$
dominate, and negative towards saturation, where $lambda_111$ wins the average.

*The driving field.* For a cylindrical coil of $N$ turns, length $l_s$ and winding radius $r$, the
field at the centre is

$ H_m = (N I) / sqrt(l_s^2 + 4 r^2). $ <eq:field>

With $N = 1200$, $l_s = 0.060$ m and $r = 0.024$ m this gives $H_m = 1.5617 times 10^4 I$
A m#super[-1] per ampere.

== Objectives

+ Assemble a Michelson interferometer from separate optical components and obtain concentric
  circular fringes.
+ Measure the number of fringe changes $n$ as a function of coil current for an iron rod and a
  nickel rod, and convert these to $Delta l$ and $Delta l slash l$ against $H_m$.
+ Determine the sign of the longitudinal magnetostriction of each from the direction in which the
  rings move, and compare both magnitudes against the accepted values.
+ Use a copper rod as a blank, to establish that the observed length change is magnetostrictive and
  not of some other origin.
+ Test the manual's assumption that $H_m$ acts uniformly over the whole 0.150 m rod, by measuring
  the field along the coil axis with a Hall probe, with the rod removed.

= Experimental Setup and Procedure

== Apparatus

#figure(
  grid(
    columns: 1, gutter: 7pt,
    image("images/full_setup.jpg", width: 63%),
    align(center, block(width: 90%, grid(
      columns: (1.46fr, 1fr), gutter: 7pt, align: bottom,
      image("images/overhead.jpg", width: 100%),
      image("images/metal_bars.jpg", width: 100%),
    ))),
  ),
  caption: [
    *The assembled interferometer.* *(a)* The bench, *(b)* the base plate from above and *(c)* two
    of the sample rods. 1 HeNe laser; 2 and 4 adjustable mirrors M1 and M2; 3 lens L, $f = +20$ mm;
    5 beam splitter; 6 coil with the sample rod through it and mirror M3 on the rod end; 7 reference
    arm mirror M4; 8 multimeter; 9 DC supply; 10 screen; 11 sample rods. The 50:50 beam splitter is
    the plate clamped at the centre of the base plate in *(b)*.
  ],
) <fig:setup>

The coil has $N = 1200$ turns, a resistance of 4 Ω, a length $l_s = 0.060$ m and a winding radius $r
= 0.024$ m. The sample rods are 0.150 m long and the ferromagnetic one is stamped Fe. The laser is a
1 mW HeNe source at $lambda = 632.8$ nm in air @ref-stone. The recommended beam path height of
130 mm was used.

== Procedure

The general procedure followed the lab manual @ref-manual. Only the settings used and the deliberate
deviations are recorded here.

The arrangement is the one shown in @fig:setup. The lens L was left out of the beam path for the
initial alignment and inserted only once the two luminous spots on the screen had been made to
coincide and flicker. Concentric circles were then obtained by adjusting M4 on its fine screws. The
sample rod was inserted into the coil with approximately equal lengths protruding at each end and
fixed with the lateral knurled screw.

The multimeter was connected in series between the supply and the coil. Currents were kept between 0 and 4 A, with time above 3 A
kept short. Before each reading the sample was premagnetised by cycling the current up and down
about the target value in the decreasing sequence given in the manual. Dwell times were approximately
60 s at each current up to 2 A, 40 s from 2 A to 3 A, and 30 s above 3 A.

The direction in which the circular fringes moved was watched at each reading, as the manual
instructs @ref-manual, and recorded as a source or a sink.

Two recording methods were used. For the iron rod and the copper blank the running ring count was
read at each current, and $n$ is the difference of that reading from its value at zero current. For
the nickel rod the changes were instead accumulated at the centre of the pattern as they passed, so
$n$ is read directly. The distinction matters for the uncertainty and is treated in #ref(<sec:unc>).

The field profile was measured separately with a Hall probe at a coil current of 1.00 A, with the
sample rod removed from the coil, at three positions along the axis the rod occupies, and with the
background recorded with the current off.


== Uncertainties and their propagation <sec:unc>

Two quantities are read directly. The pattern was read to the nearest half ring, so each ring count
carries $sigma_N = 0.5$, half the least count of the observation. The ammeter resolves 0.01 A, so
each current carries $sigma_I = 0.005$ A. Everything else in this report is derived from those two.
For a derived quantity $q(x_1, ..., x_m)$ with independent inputs, the contributions combine in
quadrature through the partial derivatives:

$ sigma_q^2 = sum_(i=1)^m ((partial q) / (partial x_i))^2 sigma_(x_i)^2. $ <eq:quad>

*The fringe change.* Where the count was read at each current, $n = N(I) - N(0)$, so $partial n
slash partial N(I) = 1$ and $partial n slash partial N(0) = -1$, and @eq:quad gives $sigma_n =
sqrt(2) sigma_N = 0.71$. Where the changes were accumulated as they passed, $n$ is a single reading
and $sigma_n = sigma_N = 0.50$. The point at zero current is the reference in both cases and carries
no uncertainty.

*The length change and the strain.* In @eq:dl the only other input is $lambda$. The adopted vacuum
wavelength of an uncalibrated HeNe laser carries a relative standard uncertainty of $1.5 times
10^(-6)$ @ref-stone, four orders of magnitude below $sigma_n slash n$, so $lambda$ is treated as
exact. The rod length $l = 0.150$ m is prescribed by the manual. The relative uncertainties follow:

$ sigma_(Delta l) = lambda / 2 sigma_n, quad
  (sigma_(Delta l \/ l)) / (Delta l \/ l) = sqrt(((sigma_n) / n)^2 + ((sigma_lambda) / lambda)^2)
  approx (sigma_n) / (|n|). $ <eq:dlerr>

Since $sigma_n$ is constant within a run, so is $sigma_(Delta l)$: 0.22 µm where the count was read
and 0.16 µm where changes were accumulated, that is $1.49 times 10^(-6)$ and $1.05 times 10^(-6)$ of
strain.

*The field.* @eq:field is linear in $I$ with the coil geometry fixed, so $partial H_m slash partial
I = N slash sqrt(l_s^2 + 4 r^2)$ and $sigma_(H_m) = 78$ A m#super[-1] at every current, with
$sigma_(H_m) slash H_m = sigma_I slash I$. That is 0.5% at 1 A and 0.13% at the top of the range,
and it is never the limiting term.

*Combinations.* The blank correction subtracts the blank from a rod that moved in the same sense and
adds it to one that moved in the opposite sense. Both derivatives are unity either way, so
$sigma_(n_c) = sqrt(sigma_n^2 + sigma_"blank"^2)$. Where the blank is interpolated between its own
readings the same form is kept with $sigma_"blank" = 0.71$ throughout, since two bracketing readings
of a drift quantised to whole fringes are not independent samples of it. A ratio $R = s_1 slash s_2$ of two strains carries
$sigma_R slash R = sqrt((sigma_1 slash s_1)^2 + (sigma_2 slash s_2)^2)$.

= Results

== The interferometer and the fringe quantum

Concentric circular fringes were obtained on the screen after inserting the lens and readjusting M4.
@fig:fringes shows the pattern. With $lambda = 632.8$ nm, @eq:dl gives a displacement of 316.4 nm
per fringe change, which on the 0.150 m rod is a strain of $2.109 times 10^(-6)$ per fringe and half
of that for the half fringes that were resolvable.

#figure(
  image("images/fringe_crop.png", width: 40%),
  caption: [
    *The interference pattern on the screen.* The concentric circular fringes of @eq:phase, formed
    after the $f = +20$ mm lens was inserted and M4 realigned. Fringe changes were counted at the
    centre of this pattern, and the sense in which the rings moved was read from it. The diffraction fringes
    on the left originate from aberrations of the lens. They do not affect 
    the primary pattern and are static throughout. 
  ],
) <fig:fringes>

== Iron and nickel

The iron rod was taken to 3.64 A and the nickel rod to 3.95 A. The iron rings contracted by one
fringe below 1.2 A and then expanded, reaching $8.00 plus.minus 0.71$ fringes of net expansion. The
nickel rings contracted steadily to $7.00 plus.minus 0.50$ fringes.

#text(size: 10.5pt)[#tbl((auto, auto, auto, auto, auto, 15pt, auto, auto, auto, auto, auto),
  table.header(
    table.cell(colspan: 5, align(center)[*Iron*]), [],
    table.cell(colspan: 5, align(center)[*Nickel*]),
    [#strong[$I$ /]#linebreak()#strong[A]],
    [#strong[$H_m$ /]#linebreak()#strong[$10^3$ A m#super[-1]]],
    [#strong[$n$]], [#strong[$|Delta l|$ /]#linebreak()#strong[µm]],
    [#strong[$Delta l \/ l$ /]#linebreak()#strong[$10^(-6)$]], [],
    [#strong[$I$ /]#linebreak()#strong[A]],
    [#strong[$H_m$ /]#linebreak()#strong[$10^3$ A m#super[-1]]],
    [#strong[$n$]], [#strong[$|Delta l|$ /]#linebreak()#strong[µm]],
    [#strong[$Delta l \/ l$ /]#linebreak()#strong[$10^(-6)$]],
  ),
  [0.06], [0.9], [0], [0.00], [0], [],      [0.06], [0.9], [0], [0.00], [0],
  [0.19], [3.0], [0], [0.00], [0], [],      [0.20], [3.1], [-1.0], [0.32], [-2.11],
  [0.50], [7.8], [-0.5], [0.16], [-1.05], [],[0.62], [9.7], [-2.0], [0.63], [-4.22],
  [0.81], [12.7], [*-1.0*], [*0.32*], [*-2.11*], [],[0.94], [14.7], [-3.0], [0.95], [-6.33],
  [1.19], [18.6], [0], [0.00], [0], [],     [1.26], [19.7], [-4.0], [1.27], [-8.44],
  [1.59], [24.8], [+1.0], [0.32], [+2.11], [],[1.76], [27.5], [-5.0], [1.58], [-10.55],
  [2.03], [31.7], [+3.0], [0.95], [+6.33], [],[1.99], [31.1], [-5.0], [1.58], [-10.55],
  [2.79], [43.6], [+4.0], [1.27], [+8.44], [],[2.43], [38.0], [-5.0], [1.58], [-10.55],
  [3.19], [49.8], [+6.0], [1.90], [+12.66], [],[2.94], [45.9], [-6.0], [1.90], [-12.66],
  [3.64], [56.8], [*+8.0*], [*2.53*], [*+16.87*], [],[3.20], [50.0], [-6.0], [1.90], [-12.66],
  [], [], [], [], [], [],                   [3.86], [60.3], [-7.0], [2.21], [-14.77],
  [], [], [], [], [], [],                   [3.95], [61.7], [*-7.0*], [*2.21*], [*-14.77*],
)]
#v(0.4em)
#align(center)[#text(size: 10pt)[
  Table 1: Iron and nickel. Positive $n$ is a lengthening rod, that is rings expanding out of the
  centre, which is the sense recorded at each reading. Uncertainties are constant down each column:
  $plus.minus 0.005$ A on $I$ and $plus.minus 0.078$ on $H_m$ throughout, and on $n$, $|Delta l|$
  and $Delta l slash l$ respectively $plus.minus 0.71$, $plus.minus 0.22$ µm and $plus.minus 1.49$
  for iron and $plus.minus 0.50$, $plus.minus 0.16$ µm and $plus.minus 1.05$ for nickel. The iron
  entry at 2.45 A records a change rather than a count and is omitted. The bold rows are the
  extremes of the two senses.
]]

The endpoints are $Delta l slash l = +(16.87 plus.minus 1.49) times 10^(-6)$ for iron at $H_m =
(5.68 plus.minus 0.01) times 10^4$ A m#super[-1], and $-(14.77 plus.minus 1.05) times 10^(-6)$ for
nickel at $(6.17 plus.minus 0.01) times 10^4$ A m#super[-1]. @fig:materials(a) plots both against
the copper blank and the relevant accepted values.

#figure(
  image("results/materials_blank.png", width: 100%),
  caption: [
    *Both rods against the blank.* *(a)* Iron contracts to $-2.11 times 10^(-6)$ by $1.27 times
    10^4$ A m#super[-1], changes sense near $1.9 times 10^4$ A m#super[-1] and then expands to
    $+(16.87 plus.minus 1.49) times 10^(-6)$, approaching $lambda_100$ from below. Nickel contracts
    monotonically to $-(14.77 plus.minus 1.05) times 10^(-6)$ and stays well short of its own
    $lambda_s$. The copper blank runs in the same sense as iron and the opposite sense to nickel, so
    correcting for it lowers the iron result and raises the nickel one. *(b)* The blank is flat at
    zero to 0.82 A and takes all three of its steps above 1.2 A, where the coil dissipation is
    largest. Error bars are the counting uncertainties of #ref(<sec:unc>), and the reference point
    at zero current carries none.
  ],
) <fig:materials>

== The copper blank

The copper rod produced no fringe change at all up to 0.82 A and $3.00 plus.minus 0.71$ fringes of
expansion by 3.78 A. At a constant 3.8 A the pattern continued to move with the current held fixed,
by approximately 2 fringes in 63 s, that is 1.9 fringes per minute.

#text(size: 10pt)[#tbl((auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
  label-col: true,
  [*$I$ / A*], [0.06], [0.20], [0.50], [0.82], [1.20], [1.61], [1.97], [2.41], [2.78], [3.20], [3.55], [3.78],
  [#strong[$H_m$ /]#linebreak()#strong[$10^3$ A m#super[-1]]], [0.9], [3.1], [7.8], [12.8], [18.7], [25.1], [30.8], [37.6], [43.4], [50.0], [55.4], [59.0],
  [*$n$*], [0], [0], [0], [0], [+1.0], [+1.0], [+1.0], [+2.0], [+2.0], [+3.0], [+3.0], [*+3.0*],
  [#strong[$Delta l \/ l$ /]#linebreak()#strong[$10^(-6)$]], [0], [0], [0], [0], [+2.11], [+2.11], [+2.11], [+4.22], [+4.22], [+6.33], [+6.33], [*+6.33*],
)]
#v(0.4em)
#align(center)[#text(size: 10pt)[
  Table 2: Copper blank, transposed. Sign convention as in Table 1. Uncertainties are
  $plus.minus 0.005$ A on $I$, $plus.minus 0.078$ on $H_m$, $plus.minus 0.71$ on $n$ and
  $plus.minus 1.49$ on $Delta l slash l$.
]]

The blank was recorded at twelve currents, so the drift it measures can be subtracted at every
reading rather than once at the endpoint. Interpolating it linearly in current between its own
points and subtracting it in the sign convention of Table 1 gives the open symbols of @fig:drift.
Linear interpolation imposes no thermal model, and the blank rejects the obvious one: $n slash I^2$
falls from 0.69 to 0.21 across the range, a factor of 3.3, so the drift does not follow the $I^2 R$
of Joule heating and is set instead by the cumulative time the coil spent energised and by the one
fringe read resolution. Because the blank is flat at $+3.0$ fringes from 3.20 A to 3.78 A, the
correction leaves both endpoints unchanged at $+5.00$ and $-10.00$ fringes.

#figure(
  image("results/drift_corrected.png", width: 100%),
  caption: [
    *The blank correction applied at every reading.* Filled symbols are the adopted measurements of
    Table 1, open symbols the same readings with the interpolated blank subtracted. *(a)* Iron. The
    correction deepens the low field contraction, which now spans two consecutive readings instead
    of one, and moves the change of sense from 1.19 A to 1.59 A, that is from $1.9$ to $2.5 times
    10^4$ A m#super[-1]. *(b)* Nickel. The three readings that sit flat at $-10.55 times 10^(-6)$
    between 1.76 A and 2.43 A are shaded. The correction removes that plateau and leaves a
    monotonic contraction, which is what two reinforcing negative constants require. Error bars on
    the corrected points are $sqrt(sigma_n^2 + sigma_"blank"^2)$ from #ref(<sec:unc>).
  ],
) <fig:drift>

== The field along the coil axis <sec:field>

At a coil current of 1.00 A, with the rod removed from the coil, the Hall probe read 6.6 mT at the
position of mirror M3, 6.0 mT at the mid-point of the coil and 1.6 mT at the position of the far rod
end, against a background of 0.25 mT with the current off. The traverse is of the empty coil, so it
gives the applied field profile and carries no contribution from the sample.
These are rough readings since the Hall probe was moved by hand and never fixed on a clamp to take the 
readings. 

#tbl((auto, auto, auto, auto), label-col: true,
  [*Position*], [*$B$ / mT*], [#strong[$B$ net of]#linebreak()#strong[background / mT]],
  [#strong[$H = B slash mu_0$ /]#linebreak()#strong[$10^3$ A m#super[-1]]],
  [Position of mirror M3], [6.6], [6.35], [5.05],
  [Coil mid-point], [6.0], [5.75], [4.58],
  [Position of the far rod end], [1.6], [1.35], [1.07],
  [Background, no current], [0.25], [0], [0],
  [@eq:field, coil centre in air], [19.63], [19.63], [15.62],
)
#v(0.4em)
#align(center)[#text(size: 10pt)[
  Table 3: Hall probe readings along the coil axis at $I = 1.00$ A with the rod removed, with the
  prediction of @eq:field for comparison. Net of background the applied field falls by a factor of
  4.7 between the two positions the rod ends occupy.
]]

= Discussion

== Summary of results

#text(size: 10pt)[#tbl((auto, auto, auto, auto), label-col: true,
  table.header([*Quantity*], [*Measured*], [*Literature*], [*Discrepancy*]),
  table.cell(colspan: 4, fill: luma(225))[*Iron*, to 3.64 A, $H_m = (5.68 plus.minus 0.01) times 10^4$ A m#super[-1]],
  [Sense of the ring motion], [expanding], [expanding @ref-manual], [agrees],
  [$|n|$], [$8.00 plus.minus 0.71$], [---], [---],
  [$|Delta l|$ / µm], [$2.53 plus.minus 0.22$], [---], [---],
  [$Delta l \/ l$, adopted / $10^(-6)$], [*$+16.87 plus.minus 1.49$*], [$lambda_100 = +21.0$], [$-20%$, $2.8 sigma$],
  [#h(0.8em) implied magnetised fraction], [$0.80 plus.minus 0.07$], [---], [---],
  [$Delta l \/ l$, blank corrected / $10^(-6)$], [$+10.55 plus.minus 2.11$], [$lambda_100 = +21.0$], [$-50%$, $5.0 sigma$],
  [#h(0.8em) the same, against $lambda_s$], [$+10.55 plus.minus 2.11$], [$lambda_s = -9.33$], [sign differs],
  [#h(0.8em) implied magnetised fraction], [$0.50 plus.minus 0.10$], [---], [---],
  table.cell(colspan: 4, fill: luma(225))[*Nickel*, to 3.95 A, $H_m = (6.17 plus.minus 0.01) times 10^4$ A m#super[-1]],
  [Sense of the ring motion], [contracting], [contracting @ref-manual], [agrees],
  [$|n|$], [$7.00 plus.minus 0.50$], [---], [---],
  [$|Delta l|$ / µm], [$2.21 plus.minus 0.16$], [---], [---],
  [$Delta l \/ l$, adopted / $10^(-6)$], [*$-14.77 plus.minus 1.05$*], [$lambda_s = -33.3$], [$-56%$, $17.6 sigma$],
  [#h(0.8em) implied magnetised fraction], [$0.44 plus.minus 0.03$], [---], [---],
  [$Delta l \/ l$, blank corrected / $10^(-6)$], [$-21.09 plus.minus 1.83$], [$lambda_s = -33.3$], [$-37%$, $6.7 sigma$],
  [#h(0.8em) implied magnetised fraction], [$0.63 plus.minus 0.05$], [---], [---],
  table.cell(colspan: 4, fill: luma(225))[*Copper blank*, to 3.78 A, $H_m = (5.90 plus.minus 0.01) times 10^4$ A m#super[-1]],
  [Sense of the ring motion], [expanding], [no magnetostriction @ref-manual], [thermal only],
  [$|n|$], [$3.00 plus.minus 0.71$], [---], [---],
  [$Delta l \/ l$ / $10^(-6)$], [$+6.33 plus.minus 1.49$], [0], [$4.2 sigma$ from zero],
  table.cell(colspan: 4, fill: luma(225))[*The two rods together*],
  [$|Delta l \/ l|_"Fe" slash |Delta l \/ l|_"Ni"$, adopted], [*$1.14 plus.minus 0.13$*], [$lambda_100 slash lambda_s = 0.631$], [$1.8 times$, $4.0 sigma$],
  [#h(0.8em) the same, blank corrected], [$0.50 plus.minus 0.11$], [$lambda_100 slash lambda_s = 0.631$], [$0.79 times$, $1.2 sigma$],
  [Magnetised fractions, adopted], [0.80 and 0.44], [should agree], [$4.6 sigma$ apart],
  [#h(0.8em) the same, blank corrected], [0.50 and 0.63], [should agree], [$1.1 sigma$ apart],
  
)]
#v(0.4em)
#align(center)[#text(size: 10pt)[
  Table 4: All results against the values they should be compared with. Bold marks the adopted
  values, which are the measurements without the blank correction, and the blank corrected values
  are given beneath each one for comparison. Crystal and saturation constants are from @ref-dapino, and the choice of
  $lambda_100$ rather than $lambda_s$ for iron is argued in #ref(<sec:interp>). The magnetised fraction is the strain divided
  by the literature value on the same row, so it carries no separate comparison. 
]]

== Interpretation <sec:interp>

*_(a) The sense of the fringe motion._* The direction of the ring motion was watched at every
reading. The iron rings contracted below about 1.2 A and expanded above it, the nickel rings
contracted throughout, and the copper rings expanded. Expanding rings are a
lengthening rod and contracting rings a shortening one @ref-manual. Those observations fix the sign
of every entry in Table 1 directly, without any argument from the optical geometry. Copper is the
check that the assignment is right. It has no magnetostriction but its rings expanded since a rod warmed
by a coil dissipating tens of watts lengthens.

*_(b) Iron changes sense, though not in the direction the crystal constants lead one to expect._*
The iron rod contracts by $1.0 plus.minus 0.71$ fringes up to 0.81 A, passes through zero near
1.19 A, then expands to $+8.00 plus.minus 0.71$ fringes. The expansion is the manual's sense
@ref-manual and unambiguous at 11 standard deviations. The contraction reverses what
#ref(<sec:physics>) predicts, where $lambda_100$ should dominate from the start, and it is not
thermal drift: the copper blank is identically zero below 0.82 A, a warming rod lengthens where this
feature shortens, and subtracting the blank at every reading deepens the dip and pushes the change
of sense out to 1.59 A (@fig:drift).

What remains is magnetic. Domain walls left pinned by an incomplete premagnetisation would suppress
the repopulation into the easy $chevron.l 100 chevron.r$ axes that drives the low field expansion,
and residual stress from drawing, with the knurled screw's transverse load, can reverse the sign of
what is left. These data separate neither. The counts alone make the dip a 1.4 standard
deviation hint, but the rings were watched at each reading and seen to reverse, which no drift of
the opposite sense can imitate. 

*_(c) Nickel against the literature._* The adopted nickel strain is $-(14.77 plus.minus 1.05) times
10^(-6)$, 56% below $|lambda_s| = 33.3 times 10^(-6)$, implying that 0.44 of the rod is magnetised.
Subtracting the blank raises it to $-(21.09 plus.minus 1.83) times 10^(-6)$, 37% below, for a
fraction of 0.63. Both fall the way the apparatus requires, since the strain divides $Delta l$ by
the full 0.150 m rod while #ref(<sec:field>) shows the applied field falling by a factor of 4.7
along that length, and the rod never saturates. That traverse was taken on the empty coil, so it
falsifies the manual's uniform field assumption, which is what it was taken to test, but gives the
applied field rather than the field in the rod and cannot fix an effective magnetised length.
The fractions rest on the accepted values alone.

*_(d) Iron against the literature._* The measured strain is positive while the tabulated
polycrystalline $lambda_s$ for iron is $-9.33 times 10^(-6)$, but these are not the same quantity:
$lambda_s$ is the saturation limit and the run never flattens, so what is measured is a point on
$lambda(H)$. Below saturation the positive $lambda_100$ governs, which is the sense observed here,
so $lambda_100 = +21 times 10^(-6)$ is the limit to read it against. The
adopted $+16.87 plus.minus 1.49$ sits 2.8 standard deviations below it, for a magnetised fraction of
0.80. Subtracting the blank lowers it to $+10.55 plus.minus 2.11$, 5.0 standard deviations below
$lambda_100$, but brings the fraction to 0.50 and the magnitude to within 0.6 standard deviations of
$|lambda_s|$.

Comparing against $lambda_s$ is in any case unsafe for iron, whose two cubic constants are equal and
opposite so the average is a near cancellation. Evaluated along single
directions @ref-dapino it ranges from $+21$ to $-21 times 10^(-6)$ with orientation, so the random
average is not a robust reference for a drawn rod stamped only Fe. 

*_(e) The two rods agree with each other only once the blank is removed._* Both rods sat in the same
coil at nearly the same current, so the magnetised fractions of *(c)* and *(d)* should match. On the
adopted values they do not: $0.80 plus.minus 0.07$ against $0.44 plus.minus 0.03$ is a gap of 4.6
standard deviations. Subtracting the blank brings them to $0.50 plus.minus 0.10$ and $0.63
plus.minus 0.05$, which differ by 1.1. Table 4 states the same comparison as a ratio. Nothing in
the correction was tuned to produce that agreement, which makes it the strongest evidence
here that the drift is real. It is still not enough to adopt the corrected values, and it is not
uniformly favourable: the same step moves iron's own comparison with $lambda_100$ from 2.8 to 5.0
standard deviations.

*_(f) What the blank establishes, and why it is not adopted._* Copper has no domains and no
magnetostriction at this precision, so its $3.00 plus.minus 0.71$ fringes are thermal. It is flat at zero
below 0.82 A and keeps drifting at 1.9 fringes per minute with the current held constant, which no
field driven effect can do. The correction is large: 38% of iron's signal in the same sense and 43% of nickel's in the
opposite one.

Transferring it between rods is the step it cannot justify, since drift accumulates with time
energised and the logged schedule gives 590 s for the copper and nickel runs against 500 s for iron.
The blank therefore over-corrects iron by roughly 15% of its drift, placing it nearer $+11.5 times
10^(-6)$ and 4.5 rather than 5.0 standard deviations below $lambda_100$. 


== Leading sources of error <sec:uncert>

+ *Thermal drift.* The largest term by far, at 38% of iron's signal and 43% of nickel's. The blank
  measures it at $plus.minus 1.49 times 10^(-6)$ over the full range and @fig:drift subtracts it at
  every reading, but that result is reported beside the measurements rather than adopted, since it
  assumes the three rods drift alike and the logged dwell times show they did not: 590 s for copper
  and nickel against 500 s for iron, enough to over-correct iron by about 15% of its drift.
+ *Effective magnetised length.* The strain is quoted per 0.150 m of rod while the applied field
  varies by a factor of 4.7 along that length (Table 3). This is a one sided systematic that can
  only reduce the quoted strain, and the magnetised fractions in Table 4 are what it implies. It is
  not included in the quoted uncertainty, because a profile at three points and one current cannot
  define it accurately. The traverse was also taken on the empty coil, so it gives the applied field
  and not the field inside the rod, which flux concentration raises and the demagnetising field of
  the rod ends lowers. Additionally, as already mentioned, the readings were taken without fixing the hall probe.
+ *Incomplete saturation.* $lambda_s$ is defined at $M = M_s$ and neither run reaches a plateau.
  Like the previous term this can only reduce the result, and the two cannot be separated by these
  data. For iron it is also why $lambda_s$ is the wrong comparison and $lambda_100$ is used instead.
+ *The reference value for iron.* Not an uncertainty in the measurement but a limit on what the
  comparison can mean, since *(d)* shows $lambda_s$ for iron ranges over the whole interval from
  $+21$ to $-21 times 10^(-6)$ with texture, and the rod's texture was never measured.
+ *Fringe counting.* $sigma_N = 0.5$ per reading, giving $sigma_n = 0.71$ where the count was read
  and 0.50 where changes were accumulated, that is $1.49 times 10^(-6)$ and $1.05 times 10^(-6)$ of
  strain through @eq:dlerr. This is the only term in the quoted error bars.
+ *Coil current.* $sigma_I = 0.005$ A gives a constant $sigma_(H_m) = 78$ A m#super[-1], at most
  0.5% anywhere in the range. Negligible against every other term.
+ *Human constraint*: The ideal method for reading $Delta n$ is the one which is used with Nickel. However, 
   this method is very difficult to perform with only one person carrying out the experiment since it 
   requires the monitoring of the fringe while also looking at the current sweep simultaneously and the quality of the measurement
   relies on being able to point the exact current where the fringe fully sank/sourced.   
+ *Takeaway.* The dominant term is the thermal drift, which is the only one of these that was
  measured and which moves both results by about 40%. The largest uncorrected term is the effective
  magnetised length, which the Hall profile shows is real but which three readings at one current
  cannot quantify. The counting uncertainty that the error bars carry is only the fifth largest term, which
  is why those bars understate the true spread and why no result here is quoted as a determination
  of $lambda_s$.

== Suggested improvements

Running the copper blank immediately before or after each rod on an identical current and dwell
schedule would make the drift subtraction a calibration measurement and support the quantitative treatment of iron & nickel data with copper subtraction. A heat sink or a duty cycle on the coil would reduce the drift at source, and returning to
zero current between points would separate it from the magnetostrictive signal directly. Replacing the visual count with a photodiode at the centre of the
pattern feeding a counter would remove both the half fringe rounding and the observer's dependence
on a steady pattern, and would make a point by point drift subtraction practical.

Three gaps are worth closing after that. A Hall probe profile taken at several currents and at more
positions, with the rod in place would convert the
single factor of 4.7 reported here into an effective magnetised length for each sample, which would
replace the manual's $l = 0.150$ m and turn the strains from lower bounds into determinations. A finer current ladder between 0.8 A and 1.6 A, with
the sense of the motion recorded at every step, would settle whether iron's low field branch is
really negative. The rod diameter should also be recorded, since without it the demagnetising
factor of the sample cannot be estimated at all. Driving the rods closer to saturation, which on an
open rod means a stronger field or a closed magnetic circuit, would make the comparison against
$lambda_s$ meaningful for iron instead of forcing the comparison against $lambda_100$. Lastly, conducting 
the experiment with two people instead of one would allow usage of the better method for all the rods.

= Conclusion

The experimental objectives were achieved for both rods. A Michelson interferometer assembled from
separate components resolved 316.4 nm per fringe change. The sense of the ring motion was recorded
at every reading and matched expectation in all three cases: iron expanded, nickel contracted, and
copper moved as thermal expansion of a warming rod requires. Iron reached $8.00 plus.minus 0.71$
fringes of net expansion at $H_m = (5.68 plus.minus 0.01) times 10^4$ A m#super[-1] and nickel $7.00
plus.minus 0.50$ fringes of contraction at $(6.17 plus.minus 0.01) times 10^4$ A m#super[-1], that
is $Delta l slash l = +(16.87 plus.minus 1.49) times 10^(-6)$ and $-(14.77 plus.minus 1.05) times
10^(-6)$, and these uncorrected values are the ones adopted. The copper blank was null below 0.82 A
and produced $3.00 plus.minus 0.71$ fringes by 3.78 A from thermal drift alone, which establishes
that both length changes are magnetostrictive in origin. Subtracting that blank at every reading
gives $+(10.55 plus.minus 2.11) times 10^(-6)$ and $-(21.09 plus.minus 1.83) times 10^(-6)$, which
is reported alongside but not adopted, since the drift was measured on a run 90 s longer than the
iron one and transferring it between rods is the least secure step in the analysis.

As predicted from the tabulated crystal constants, the two materials behaved differently in the way
those constants require. Nickel's reinforce and it contracts at every field, while iron's oppose and
its strain changes sense across the range. On the adopted values nickel reaches 44% of its accepted
saturation value and iron 80% of $lambda_100$, fractions that ought to match, since both rods sat in
the same coil, and do not. The blank correction brings them to 63% and 50%, which agree to 1.1
standard deviations, and that is the strongest internal evidence that the thermal
drift is real and that the copper rod measures it. What the experiment does not deliver is $lambda_s$ for either material, since
neither rod was driven to saturation, and for iron the tabulated value is in any case a near
cancellation of two equal and opposite constants that any texture would overturn.

= References

#bibliography("refs.bib", style: "ieee", title: none)

= AI Usage Declaration

I declare that I have used AI in the preparation of this assignment. Claude was used to generate the typst template that 
is used to typeset this report and also to help with the analysis scripts used in the data analysis. Claude
was also used to help in debugging when typst or analysis code files refused 
to compile. All measurements, the decision of which runs to keep and which to discard,
the physical interpretation, the discussions and the conclusions are my own.

#pagebreak()

#counter(figure.where(kind: image)).update(0)
#show figure.where(kind: image): set figure(numbering: n => "A." + str(n))

#heading(numbering: none)[Appendix A: The discarded runs] <sec:appendix>

Three runs were taken before the measurements of Section 3, while the method was still being
established. None of them contributes to the results or the discussion, for the reasons below, and
they are recorded here so that the decision to discard them is visible rather than hidden. The log
labels the third as a repeat iron run. The first two are unlabelled and were taken before the
labelled iron run, so they are presumed to be iron as well.

Run 1 took its first point without premagnetisation, and neither run 1 nor run 2 used a controlled
dwell at each current, so the thermal drift that the copper blank later measured at 1.9 fringes per
minute entered each point by an unknown amount. Run 3 used a fixed 60 s dwell but was abandoned at
0.85 A after four points, and its log records magnitudes without a sense.

#figure(
  image("results/iron_discarded.png", width: 66%),
  caption: [
    *The three discarded runs.* Plotted on the sign convention of #ref(<sec:interp>). No run leaves
    the $plus.minus 1 sigma$ counting band by more than one fringe, and the three do not agree. Run
    1 expands from the start, run 2 contracts and then expands as the kept iron run does, and run 3
    recorded magnitudes only and is drawn as positive. None reaches beyond $2.8 times 10^4$ A
    m#super[-1], less than half the field at which the kept runs were measured. Error bars as in
    #ref(<sec:unc>).
  ],
) <fig:discarded>

@fig:discarded shows why the runs carry no result. Every net change is one or two fringes, which is
comparable to the $plus.minus 0.71$ counting uncertainty on a single difference, and the three do
not agree on where the sense changes or whether it changes at all. Run 2 reproduces the contraction
then expansion of the kept iron run, which is the one encouraging feature among them, but at one
fringe it resolves nothing and nothing in Section 4 rests on it.
