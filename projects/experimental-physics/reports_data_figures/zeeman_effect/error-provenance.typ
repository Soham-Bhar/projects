// ─────────────────────────────────────────────────────────────────────────────
//  PC3193 Experimental Physics — Zeeman Effect
//  Companion note: provenance of every uncertainty in the report
//  Soham Bhar
// ─────────────────────────────────────────────────────────────────────────────

#set document(title: "Zeeman Effect: Error Provenance", author: "Soham Bhar")

#set page(
  paper: "a4",
  margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
  numbering: "1",
)

#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true, leading: 0.72em)
#set heading(numbering: "1.1")
#set math.equation(numbering: none)

#let C-toc-title  = rgb("#0000ff")
#let C-toc-entry  = rgb("#000080")
#let C-box-bg     = rgb("#f0fdf4")
#let C-tbl-header = luma(210)
#let C-tbl-stripe = luma(245)
#let C-raw        = rgb("#7f1d1d")
#let C-note-bg    = rgb("#fffbeb")
#let C-note-line  = rgb("#b45309")

#let tbl(cols, ..cells) = table(
  columns: cols, stroke: 0.5pt, inset: 5pt,
  fill: (col, row) => if row == 0 { C-tbl-header }
                      else if calc.odd(row) { C-tbl-stripe } else { white },
  ..cells,
)

// a flagged editorial judgement, as opposed to something the data forces
#let judgement(body) = block(
  width: 100%, inset: 8pt, radius: 3pt, fill: C-note-bg,
  stroke: (left: 2pt + C-note-line),
  text(size: 10pt)[*Judgement call.* #body],
)

#show figure.caption: set text(size: 9.5pt)

// ── Title ────────────────────────────────────────────────────────────────────
#align(center)[
  #v(0.3em)
  #text(size: 21pt, weight: "bold")[Where Every Error Bar Comes From]
  #v(0.3em)
  #text(size: 14pt)[Companion note to the Zeeman Effect report]
  #v(0.3em)
  #text(size: 13pt)[Soham Bhar #h(1em) #h(1em) PC3193]
  #v(0.5em)
  #line(length: 100%, stroke: 0.8pt)
]
#v(0.8em)

#block(width: 100%, inset: 10pt, radius: 4pt, fill: C-box-bg, stroke: 0.5pt + black)[
  #text(size: 10.5pt)[
    Every $plus.minus$ in the report descends from exactly two assumed bounds and one set of
    repeated readings. This note follows that descent number by number, so that any uncertainty
    quoted in the report can be traced back to a spreadsheet cell or to a stated assumption.
    Nothing here is new analysis. Numbers in #text(fill: C-raw)[dark red] are raw readings copied
    from `data.xlsx`; everything else is computed from them. Shaded boxes mark the points where a
    choice was made rather than a calculation performed, since those are the places an examiner
    will press.
  ]
]

#v(0.8em)

#align(center)[
  #show outline.entry: it => text(size: 11pt, weight: "bold", fill: C-toc-entry)[#it]
  #outline(title: [#text(size: 14pt, weight: "bold", fill: C-toc-title)[Contents] #v(0.6em)],
           indent: 1.2em, depth: 2)
]

#pagebreak()

// ─────────────────────────────────────────────────────────────────────────────
= The shape of the whole chain
// ─────────────────────────────────────────────────────────────────────────────

Six levels separate a raw micrometer reading from the final $plus.minus 0.07$ on $e slash m$. Each
section below is one level, and each takes as input only the output of the level above it.

#tbl((0.07fr, 0.30fr, 0.63fr),
  text(weight: "bold")[Level], text(weight: "bold")[What it produces],
  text(weight: "bold")[Where it is used in the report],
  [0], [The two assumed bounds, 0.005 mm and 5 mT], [Section 3.1, the two bold paragraphs],
  [1], [SD and SEM of the five repeats at each point], [Tables 4 and 5, columns 4 and 5],
  [2], [$u(s)$ and $u(d s)$, bound combined with SEM], [Tables 4 and 5, last columns],
  [3], [Bounds on the plate constants $d$ and $n$], [Table 2, rows 4 and 5],
  [4], [$u(e slash m)$ at one field, 4.8%], [Table 2 total, Table 7 last column],
  [5], [$u(e slash m)$ from the four-field fit, 4.0%], [The headline result],
  [6], [$u(Delta lambda)$, $u(Delta nu)$, $u(mu_B)$, $u(m)$], [Tables 7 and 8],
)

#v(0.5em)

Two facts about the structure are worth stating before the arithmetic, because they explain most
of the behaviour of the budget.

*The chain has only two independent primitive inputs.* Everything traces back to the 0.005 mm
micrometer bound and the 5 mT field bound, plus the scatter of the readings themselves. The plate
constants contribute, but negligibly. There is no third large source hiding anywhere.

*The micrometer bound enters twice, not once.* The working equation contains the ratio
$d s slash s$, and both the numerator and the denominator are micrometer readings taken the same
way through the same eyepiece. This is why that one bound ends up carrying 97% of the variance,
and it is the single most important structural fact about the experiment.

// ─────────────────────────────────────────────────────────────────────────────
= Level 0: the two assumed bounds
// ─────────────────────────────────────────────────────────────────────────────

These are not measured. They are assigned, and the whole budget stands or falls with them.

== The micrometer bound, 0.005 mm per setting

*What it covers.* Two physical defects of the apparatus, combined into one number. First, the
drive knob grinds directly against the metal of the stage and has worn shallow grooves into it, so
the crosshair does not advance smoothly and tends to settle at preferred positions. Second, the
fringes retain a visible thickness even at the best focus the eyepiece allows, so the observer
judges where the centre of a line of finite width lies rather than reading a sharp edge.

*What it is not.* It is not the resolution of the gauge, which is 1 µm, and it is not the
repeatability of the readings, which is measured separately in Level 1. It is a bound on how far
a single setting can sit from the true line centre.

#judgement[
  The size, 0.005 mm, is an estimate made at the bench, not a calibration result. It is five times
  the display resolution. If an examiner challenges it, the honest answer is that the total scales
  almost linearly with it: halving it to 0.0025 mm would take the 20 A total from 4.8% to
  3.8%, and doubling it to 0.010 mm would take it to 7.5%.
]

== The averaging over five settings

Five settings were made at every point, so the mean of those five is what the report quotes. A
random error of 0.005 mm on each individual setting becomes

$ u_"read" = 0.005 / sqrt(5) "mm" = 0.002236 "mm" = 2.236 " µm" $

on the mean. This is the number that actually enters every later stage, and it appears in
the report as "0.0022 mm".

#judgement[
  Dividing by $sqrt(5)$ assumes the five settings are *independent*, which is the standard
  assumption for a mean. A drive that tends to stop at the same preferred positions makes that only
  approximately true, and the part of the error that is a fixed bias in judging the line centre does
  not average down at all. Section 4.2(e) of the report treats exactly that residue, and bounds it
  at $7.1 plus.minus 3.1$ µm in $d s$. So this $sqrt(5)$ is the optimistic end of the range.
]

== The field bound, 5 mT

*What it covers.* Almost entirely the fact that $B$ and $d s$ were never measured at the same
moment. During the calibration the Hall probe sat in the lamp position; during the optical
measurements the lamp sat there instead. In a tapered pole gap the field varies with position, and
the two cannot have been seated identically.

*What else it absorbs.* The sweep-direction difference of $2.4 plus.minus 2.5$ mT measured in
Section 3.2, and the few millitesla of scatter on the teslameter display noted at the bench. Both
are smaller than the placement term.

*What it is not.* It is not supply instability, which was visibly small, and it is not an
instrument specification for the teslameter.

#v(0.4em)

At the working field this is $5 slash 603 = 0.83%$, which turns out to be only the third largest
term in the budget. Doubling it to 10 mT would raise the 20 A total from 4.8% only to 5.0%, so the
exact value matters much less than it might appear.

// ─────────────────────────────────────────────────────────────────────────────
= Level 1: the raw repeats
// ─────────────────────────────────────────────────────────────────────────────

Every measured point is five readings, recorded in rows 52 to 56 of `data.xlsx`. The two
statistics taken from them are the sample standard deviation $sigma$, with $N-1 = 4$ in the
denominator, and the standard error of the mean, $"SEM" = sigma slash sqrt(5)$.

== Fringe separations at zero field

#tbl((0.19fr, 0.34fr, 0.12fr, 0.12fr, 0.11fr, 0.12fr),
  text(weight: "bold")[Interval], text(weight: "bold")[Five raw readings (µm)],
  text(weight: "bold")[Mean], text(weight: "bold")[$sigma$],
  text(weight: "bold")[SEM], text(weight: "bold")[Column],
  [$n-1 arrow.r n$], text(fill: C-raw)[161, 173, 173, 178, 173], [171.6], [6.31], [2.82], [D],
  [$n arrow.r n+1$], text(fill: C-raw)[147, 169, 170, 159, 166], [162.2], [9.52], [4.26], [B],
  [$n+1 arrow.r n+2$], text(fill: C-raw)[147, 144, 148, 146, 144], [145.8], [1.79], [0.80], [C],
)

#v(0.4em)

The adopted interval, $n arrow.r n+1$, happens to be the *noisiest* of the three. Its spread of
147 µm to 170 µm is 14% of its own mean. That is not a reason to prefer a different interval,
since the choice is fixed by which fringe carried the triplet, but it is why $u(s)$ is largest for
the interval the report actually uses.

== Splittings at the four fields

The recorded quantity at each current is $2 d s$, the full separation of the two outer $sigma$
components, so every statistic in this table refers to $2 d s$ and must be halved to reach $d s$.

#tbl((0.11fr, 0.33fr, 0.12fr, 0.11fr, 0.11fr, 0.11fr, 0.11fr),
  text(weight: "bold")[Current], text(weight: "bold")[Five raw $2 d s$ readings (µm)],
  text(weight: "bold")[Mean], text(weight: "bold")[$sigma$], text(weight: "bold")[SEM],
  text(weight: "bold")[$d s$], text(weight: "bold")[Column],
  [20 A], text(fill: C-raw)[72, 75, 71, 75, 80], [74.6], [3.51], [1.57], [37.30], [E],
  [16 A], text(fill: C-raw)[69, 62, 66, 63, 63], [64.6], [2.88], [1.29], [32.30], [F],
  [12 A], text(fill: C-raw)[57, 55, 51, 48, 55], [53.2], [3.63], [1.63], [26.60], [G],
  [8 A],  text(fill: C-raw)[40, 48, 43, 26, 37], [38.8], [8.23], [3.68], [19.40], [H],
)

#v(0.4em)

*The 8 A row is the problem row.* Its spread, 26 µm to 48 µm, is almost as large as its mean. The
reading of 26 µm is the single obvious outlier in the whole dataset. Removing it would change the
8 A mean from 38.8 µm to 42.0 µm and cut $sigma$ from 8.23 µm to 4.69 µm.

#judgement[
  The outlier was kept. With only five readings at a point and four points in the fit, there is no
  defensible statistical test that rejects it, and discarding the one reading that pulls the result
  in an unhelpful direction is exactly the kind of choice that invalidates an error bar. The cost
  is that the 8 A point carries the largest uncertainty in the fit and therefore the least weight,
  which is the correct outcome either way.
]

// ─────────────────────────────────────────────────────────────────────────────
= Level 2: combining the bound with the scatter
// ─────────────────────────────────────────────────────────────────────────────

The SEM says how reproducible the setting was. The 2.236 µm bound says how far the whole set of
settings might sit from the truth. They are different things, so they add in quadrature:

$ u = sqrt("SEM"^2 + u_"read"^2), wide u_"read" = 2.236 " µm" $

== Fringe separation

#tbl((0.20fr, 0.42fr, 0.19fr, 0.19fr),
  text(weight: "bold")[Interval], text(weight: "bold")[Arithmetic],
  text(weight: "bold")[$u(s)$ (µm)], text(weight: "bold")[Relative],
  [$n-1 arrow.r n$], [$sqrt(2.82^2 + 2.236^2) = sqrt(7.95 + 5.00)$], [3.60], [2.10%],
  [*$bold(n arrow.r n+1)$*], [$sqrt(4.26^2 + 2.236^2) = sqrt(18.14 + 5.00)$], [*4.81*], [*2.97%*],
  [$n+1 arrow.r n+2$], [$sqrt(0.80^2 + 2.236^2) = sqrt(0.64 + 5.00)$], [2.37], [1.63%],
)

#v(0.4em)

Note what happens in the last row. Its SEM is only 0.80 µm, so the 2.236 µm bound dominates
completely and sets 94% of its variance. Had the bound been left out, that interval would have
claimed a precision of 0.8 µm, which a worn drive plainly does not support. This is the clearest
single illustration of why the Level 0 bound is needed at all.

== Half-splitting

Because the readings are of $2 d s$, both the SEM and the bound are combined first and the result
is then halved:

$ u(d s) = 1/2 sqrt("SEM"_(2 d s)^2 + u_"read"^2) $

#tbl((0.11fr, 0.40fr, 0.16fr, 0.16fr, 0.17fr),
  text(weight: "bold")[Current], text(weight: "bold")[Arithmetic],
  text(weight: "bold")[$u(2 d s)$], text(weight: "bold")[$u(d s)$],
  text(weight: "bold")[Relative],
  [20 A], [$sqrt(1.57^2 + 2.236^2) = sqrt(2.46 + 5.00)$], [2.73], [1.37], [3.66%],
  [16 A], [$sqrt(1.29^2 + 2.236^2) = sqrt(1.66 + 5.00)$], [2.58], [1.29], [3.99%],
  [12 A], [$sqrt(1.63^2 + 2.236^2) = sqrt(2.64 + 5.00)$], [2.76], [1.38], [5.20%],
  [8 A],  [$sqrt(3.68^2 + 2.236^2) = sqrt(13.54 + 5.00)$], [4.31], [2.15], [11.10%],
)

#v(0.4em)

The absolute uncertainty is nearly constant across the first three fields, at 1.3 µm to 1.4 µm,
because it is dominated by the fixed bound rather than by the scatter. The *relative* uncertainty
nevertheless triples from 20 A to 8 A, simply because the same absolute error occupies a larger
fraction of a smaller splitting. This is why the low-field points contribute so little to the fit.

#judgement[
  Adding the SEM and the bound in quadrature counts the random part of the setting error twice,
  because the repeats already contain it. The alternative, taking whichever is larger, would give
  $u(d s) = 1.12$ µm at 20 A instead of 1.37 µm. The quadrature sum was chosen as the conservative
  option and the report says so explicitly.
]

// ─────────────────────────────────────────────────────────────────────────────
= Level 3: the plate constants
// ─────────────────────────────────────────────────────────────────────────────

Both $d = 4.04$ mm and $n = 1.4567$ come from the lab manual, which quotes no uncertainty for
either. The bounds below are therefore assigned by the last quoted digit.

*Thickness.* $u(d) = 0.005$ mm against $d = 4.04$ mm gives $0.005 slash 4.04 = 0.12%$. It enters
the working equation to the first power, so 0.12% is also its contribution.

*Refractive index.* $u(n) = 5 times 10^(-5)$. This one does not enter to the first power. The
plate constant is $2 d sqrt(n^2 - 1)$, so differentiating gives a sensitivity factor

$ n / (n^2 - 1) = 1.4567 / (1.4567^2 - 1) = 1.4567 / 1.1220 = 1.30 $

and the contribution is $1.30 times 5 times 10^(-5) = 0.0065%$, which is smaller than the
thickness term by a factor of nineteen.

#v(0.4em)

Together these two terms account for 0.07% of the total variance. They are carried through the
budget only to demonstrate that the manufacturer's constants are not a limitation, which is worth
establishing because they are the only inputs the experimenter cannot check.

// ─────────────────────────────────────────────────────────────────────────────
= Level 4: propagation into $e slash m$ at one field
// ─────────────────────────────────────────────────────────────────────────────

The working equation is a pure product of powers,

$ e/m = (4 pi c)/(2 d sqrt(n^2-1)) dot 1/B dot (d s)/s
      prop (d s)^1 s^(-1) B^(-1) d^(-1) (n^2-1)^(-1 slash 2), $

so there are no partial derivatives to evaluate. Relative uncertainties simply add in quadrature,
each weighted by its power, and every power here is $plus.minus 1$ except the refractive index
term handled above.

== The five terms at 603 mT

#tbl((0.17fr, 0.26fr, 0.17fr, 0.21fr, 0.19fr),
  text(weight: "bold")[Term], text(weight: "bold")[Value],
  text(weight: "bold")[Relative], text(weight: "bold")[Squared], text(weight: "bold")[Share],
  [$d s$], [$37.30 plus.minus 1.37$ µm], [3.661%], [13.40], [58.5%],
  [$s$], [$162.20 plus.minus 4.81$ µm], [2.966%], [8.80], [38.4%],
  [$B$], [$603 plus.minus 5$ mT], [0.829%], [0.687], [3.0%],
  [$d$], [$4.04 plus.minus 0.005$ mm], [0.124%], [0.015], [0.07%],
  [$n$], [$1.4567 plus.minus 0.00005$], [0.0065%], [0.00004], [$<0.01%$],
  [*Sum*], [], [], [*22.90*], [*100%*],
)

#v(0.4em)

$ u(e slash m) slash (e slash m) = sqrt(22.90) % = 4.79% approx 4.8% $

The share column is each squared term divided by the sum, which is why the two micrometer terms
together give $(13.40 + 8.80) slash 22.90 = 97%$. That 97% is quoted five times in the report, in
the abstract, at the end of Section 3.1, in Section 4.2(a), in Section 4.3 and in the conclusion,
and this table is the only place it is derived.

== The result at 20 A

$ e/m = 4.4018 times 10^11 times 0.2300 / 0.6030 = 1.679 times 10^11 " C kg"^(-1) $
$ u(e slash m) = 1.679 times 10^11 times 0.0479 = 0.080 times 10^11 " C kg"^(-1) $

giving $(1.68 plus.minus 0.08) times 10^11$ C kg#super[−1], which is $1.0 sigma$ below the CODATA
value. The prefactor $4.4018 times 10^11$ is $4 pi c slash (2 d sqrt(n^2-1))$ and carries no
uncertainty of its own beyond the 0.12% already counted.

== The same calculation at the other three fields

#tbl((0.12fr, 0.15fr, 0.15fr, 0.15fr, 0.21fr, 0.22fr),
  text(weight: "bold")[$B$ (mT)], text(weight: "bold")[$u(d s) slash d s$],
  text(weight: "bold")[$u(s) slash s$], text(weight: "bold")[$u(B) slash B$],
  text(weight: "bold")[Total], text(weight: "bold")[$e slash m$ ($10^11$)],
  [603], [3.66%], [2.97%], [0.83%], [4.79%], [$1.68 plus.minus 0.08$],
  [504], [3.99%], [2.97%], [0.99%], [5.07%], [$1.74 plus.minus 0.09$],
  [381], [5.20%], [2.97%], [1.31%], [6.13%], [$1.89 plus.minus 0.12$],
  [255], [11.10%], [2.97%], [1.96%], [11.65%], [$2.07 plus.minus 0.24$],
)

#v(0.4em)

The $u(s) slash s$ column is constant down the table because the same single measurement of $s$
is used at every field. This matters for the fit in the next section, since it means that term is
*common* to all four points and cannot average away.

// ─────────────────────────────────────────────────────────────────────────────
= Level 5: the four-field fit
// ─────────────────────────────────────────────────────────────────────────────

The adopted result does not come from one field. It comes from the slope of a line through the
origin fitted to all four $(B, d s)$ points,

$ k = (sum B_i d s_i) / (sum B_i^2) = 65.06 " µm/T", wide
  e/m = (4 pi c)/(2 d sqrt(n^2-1)) dot k/s = 1.766 times 10^11. $

== Why the propagation formula cannot simply be reused

The four points do not have independent errors. They share the same single measurement of $s$ and
the same 5 mT field bound, so pushing all five terms through the slope formula as though the points
were independent would divide those shared terms by about $sqrt(4)$. Since $s$ alone is 2.97%, that
understates the total badly. The fix is not a more elaborate calculation but a separation. One term
averages down, three do not, and they are handled apart and then combined.

== Step 1: the independent term

The four measurements of $d s$ were made at different currents from separate sets of five settings,
so their errors are independent. Propagating them through the unweighted through-origin slope
$k = sum B_i d s_i slash sum B_i^2$ gives a closed form,

$ u(k) = (sqrt(sum_i B_i^2 u(d s_i)^2)) / (sum_i B_i^2) = 1.566 " µm/T", $

against $k = 65.06$ µm/T, so *2.41%*. Compare the 3.66% that the single 20 A field carries. This is
the only term that improves, and it improves by less than $sqrt(4)$ because the four points are
weighted by $B_i^2$ and the noisiest point, 8 A, also has the smallest weight.

== Step 2: the shared field term

The probe placement is one error, not four. Shifting every field by the same $plus.minus 5$ mT and
refitting gives $k = 64.392$ µm/T and $65.735$ µm/T, so half the range is 0.672 µm/T, or *1.03%*.
No differentiation is needed, and the shift is small enough that the response is linear to three
figures.

Note that this is *larger* than the 0.83% the same bound contributes at 603 mT alone. An additive
offset of 5 mT is 2.0% of the 255 mT point, so the low-field end of the sweep is more exposed to it
than the single high field is.

== Step 3: the shared scale terms

Because $e slash m = (4 pi c slash 2 d sqrt(n^2-1)) dot k slash s$, the fringe separation and the
plate constants multiply the result and have nothing to do with the fit. They enter at face value:
*2.97%* for $s$, *0.12%* for $d$ and *0.007%* for $n$.

== Step 4: quadrature

#tbl((0.26fr, 0.17fr, 0.18fr, 0.19fr, 0.20fr),
  text(weight: "bold")[Term], text(weight: "bold")[Kind],
  text(weight: "bold")[Relative], text(weight: "bold")[Squared],
  text(weight: "bold")[Share],
  [$d s$, four points], [independent], [2.406%], [5.79], [37.0%],
  [$B$, probe placement], [shared], [1.032%], [1.07], [6.8%],
  [$s$, fringe separation], [shared], [2.966%], [8.80], [56.1%],
  [$d$, plate thickness], [shared], [0.124%], [0.015], [0.1%],
  [$n$, refractive index], [shared], [0.0065%], [0.00004], [$<0.01%$],
  [*Total*], [], [*3.958%*], [*15.67*], [*100%*],
)

#v(0.4em)

$ u(e slash m) = 1.766 times 10^11 times 0.03958 = 0.070 times 10^11 " C kg"^(-1) $

which the report rounds to 4.0%. A 300,000-trial Monte Carlo over the same inputs returns 3.961%,
so the two agree to 0.07% of each other and nothing is lost by taking the simpler route.

== What the breakdown shows that the single-field budget does not

The balance of the budget changes when the fit is used. At one field the splitting dominates, 59%
against 38% for the fringe separation. Across four fields the splitting term averages down and the
order reverses, so $s$ carries 56% and $d s$ only 37%.

The practical reading is that the gain from four fields is real but small, 4.8% to 4.0%, and it is
capped by the single measurement of $s$. Measuring $s$ five more times would now help more than
measuring at five more fields.

#judgement[
  Adopting the fit rather than the single 20 A field is a choice, and it is worth 5%: the fit gives
  $1.77 times 10^11$ and the single field gives $1.68 times 10^11$. The manual prescribes the
  single field. The fit was adopted because it uses all the data and is less exposed to the
  dominant term, but an examiner is entitled to ask why the answer closer to CODATA was the one
  chosen. The honest reply is that the two agree within $0.8 sigma$, so the choice does not
  manufacture the agreement, and both values are reported.
]

// ─────────────────────────────────────────────────────────────────────────────
= Level 6: the derived quantities
// ─────────────────────────────────────────────────────────────────────────────

These inherit their uncertainties wholesale, since each is the result multiplied by an exact
constant.

#tbl((0.20fr, 0.30fr, 0.22fr, 0.28fr),
  text(weight: "bold")[Quantity], text(weight: "bold")[From],
  text(weight: "bold")[Relative], text(weight: "bold")[Result],
  [$Delta lambda$ at 603 mT], [$(d s slash s) lambda^2 slash K$], [4.71%],
    [$11.1 plus.minus 0.5$ pm],
  [$Delta nu$ at 603 mT], [$c (d s slash s) slash K$], [4.71%], [$8.06 plus.minus 0.38$ GHz],
  [$mu_B$], [$(e slash m) h slash 4 pi$], [3.96%], [$(9.3 plus.minus 0.4) times 10^(-24)$ J/T],
  [$m$], [$e slash (e slash m)$ with $e$ fixed], [3.96%], [$(9.1 plus.minus 0.4) times 10^(-31)$ kg],
)

#v(0.4em)

The first two carry 4.71% rather than 4.79% because the field drops out of them entirely. They are
properties of the *spectrum*, not of the magnet, so only $d s$ and $s$ contribute, giving
$sqrt(3.66^2 + 2.97^2) = 4.71%$.

The last two carry 3.96% because they are derived from the four-field fit. Note that $u(mu_B)$ is
$9.3093 times 0.0396 = 0.369$, which rounds to 0.4 at one significant figure. Writing
$9.3 plus.minus 0.4$ is correct rounding, not a transcription error, though the ratio looks
coarse.

// ─────────────────────────────────────────────────────────────────────────────
= The fit diagnostics and where their numbers come from
// ─────────────────────────────────────────────────────────────────────────────

These are not uncertainties on a result, but they are quoted with the same authority and will be
asked about.

== $chi^2 = 5.6$ on three degrees of freedom

$ chi^2 = sum_i ((d s_i - k B_i) / u(d s_i))^2 $

with residuals $-1.93, -0.50, +1.81, +2.84$ µm against $u(d s)$ of $1.37, 1.29, 1.38, 2.15$ µm.
Four points minus one fitted parameter gives three degrees of freedom, and $p = 0.13$. The
expected value of $chi^2$ is 3, so 5.6 is high but not high enough to reject proportionality at
any conventional level.

*What it tells you about the error bars.* A $chi^2$ well below 3 would mean the quoted errors are
too large. At 5.6 they are, if anything, slightly too small, which is the opposite of the failure
mode that an inflated budget would produce.

== The zero-field offset, $7.1 plus.minus 3.1$ µm

A weighted straight-line fit with a free intercept, using the same $u(d s)$ as weights, returns an
intercept of 7.14 µm with a standard error of 3.10 µm, which is $2.3 sigma$ from zero. Adding that
one parameter drops $chi^2$ from 5.60 to 0.13, an improvement worth $p = 0.02$.

*The contrast that matters.* Weighting by the repeat SEM alone, with the 2.236 µm bound removed,
the same fit returns $7.50 plus.minus 2.11$ µm, which is $3.6 sigma$. The central value barely
moves; only the error bar changes. This is the cleanest demonstration in the report that the
repeats alone understate the uncertainty, and it is why the offset is reported as a bound rather
than as a measurement.

*Why it is not corrected out.* Over a field range of only a factor 2.4, the fitted slope and
intercept are 97% anticorrelated. The slope that accompanies the free intercept gives
$1.36 times 10^11$ C kg#super[−1], which is 23% low. The data cannot determine both at once.

// ─────────────────────────────────────────────────────────────────────────────
= Master index
// ─────────────────────────────────────────────────────────────────────────────

Every uncertainty that appears in the report, with its origin.

#[
#show table: set text(size: 9.5pt)
#tbl((0.26fr, 0.17fr, 0.57fr),
  text(weight: "bold")[Quantity as quoted], text(weight: "bold")[Where],
  text(weight: "bold")[Origin],
  [$0.005$ mm per setting], [Sec 3.1], [Assigned at the bench. Worn drive plus finite fringe width.],
  [$0.0022$ mm], [Sec 3.1], [$0.005 slash sqrt(5)$, five settings per point.],
  [$5$ mT], [Sec 3.1], [Assigned. Probe and lamp not in the same spot.],
  [SEM 2.8, 4.3, 0.8 µm], [Table 4], [$sigma slash sqrt(5)$ of five raw readings.],
  [$u(s) = 3.6, 4.8, 2.4$ µm], [Table 4], [SEM in quadrature with 2.236 µm.],
  [$u(d s) = 1.4, 1.3, 1.4, 2.2$ µm], [Table 5], [Half of (SEM of $2 d s$ in quadrature with 2.236 µm).],
  [$74.6 plus.minus 2.7$ µm], [Table 8], [$2 times u(d s)$ at 20 A.],
  [$0.12%$ on $d$], [Table 2], [Last quoted digit of 4.04 mm.],
  [$0.007%$ on $n$], [Table 2], [$5 times 10^(-5)$ times sensitivity $n slash (n^2-1) = 1.30$.],
  [Shares 59, 38, 3.0%], [Table 2], [Each squared relative term over their sum, 22.90.],
  [Total $4.8%$], [Table 2], [$sqrt(22.90)$, quadrature of five terms at 603 mT.],
  [Total $4.0%$], [Table 2], [Shared terms split from the independent one, then quadrature.],
  [$1.68 plus.minus 0.08$], [Table 7], [$4.79%$ of $1.679 times 10^11$.],
  [$1.77 plus.minus 0.07$], [Sec 3.4], [$3.96%$ of $1.766 times 10^11$, by the four steps of Section 6.],
  [$11.1 plus.minus 0.5$ pm], [Table 7], [$4.71%$, field term excluded.],
  [$8.06 plus.minus 0.38$ GHz], [Table 7], [$4.71%$, field term excluded.],
  [$9.3 plus.minus 0.4$], [Table 8], [$3.96%$ of $9.3093 times 10^(-24)$, rounded to 1 s.f.],
  [$9.1 plus.minus 0.4$], [Table 8], [$3.96%$ of $9.0749 times 10^(-31)$, rounded to 1 s.f.],
  [$chi^2 = 5.6$, $p = 0.13$], [Sec 3.4], [Residuals over $u(d s)$, three degrees of freedom.],
  [$7.1 plus.minus 3.1$ µm], [Sec 4.2(e)], [Weighted free-intercept fit, weights $1 slash u(d s)^2$.],
  [$7.5 plus.minus 2.1$ µm], [Sec 4.2(e)], [Same fit with the 2.236 µm bound removed from the weights.],
  [$2.4 plus.minus 2.5$ mT], [Sec 4.2(b)], [Mean and SD of 16 up-sweep to down-sweep differences.],
  [$1.1 sigma$ between $n$ and $n-1$], [Sec 4.2(c)], [Difference of the two fits over their combined uncertainty.],
)
]

#v(0.6em)

#block(width: 100%, inset: 9pt, radius: 3pt, fill: C-box-bg, stroke: 0.5pt + black)[
  #text(size: 10pt)[
    *The one-sentence summary.* Two assigned bounds and twenty raw micrometer readings produce
    everything above, the micrometer bound enters twice because the result is a ratio of two
    lengths measured the same way, and that is the whole reason the final uncertainty is 4% rather
    than the 1% the field calibration and the plate constants would allow.
  ]
]
