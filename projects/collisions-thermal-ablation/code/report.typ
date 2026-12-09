// ─────────────────────────────────────────────────────────────────────────────
//  PC3246 Astrophysics I - Asteroid Deflection Term Project
//  Project Report
// ─────────────────────────────────────────────────────────────────────────────

#set document(title: "Asteroid Deflection: Orbital Requirements and Two Intervention Mechanisms",
              author: "Soham Bhar")

#set page(paper: "a4", margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
          numbering: "1")
#set text(font: "New Computer Modern", size: 10.5pt)
#set par(justify: true, leading: 0.65em, spacing: 0.58em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: "Equation")

// ---- palette -----------------------------------------------------------------
#let C-toc-title    = rgb("#0000ff")
#let C-toc-entry    = rgb("#000080")
#let C-abs-bg       = rgb("#f0fdf4")
#let C-abs-border   = rgb("#000000")
#let C-tbl-header   = luma(210)
#let C-tbl-stripe   = luma(245)

#show figure.where(kind: image): set figure(numbering: n => "A." + str(n))
#show figure.caption: set text(size: 9.5pt)

#show heading.where(level: 1): it => block(above: 0.95em, below: 0.5em)[
  #text(size: 12.5pt, weight: "bold")[#counter(heading).display() #h(0.4em) #it.body]]
#show heading.where(level: 2): it => block(above: 0.8em, below: 0.4em)[
  #text(size: 11.5pt, weight: "bold")[#counter(heading).display() #h(0.4em) #it.body]]

#let tbl(cols, ..cells) = table(
  columns: cols, stroke: 0.5pt, inset: 4pt,
  fill: (col, row) => if row == 0 { C-tbl-header }
                      else if calc.odd(row) { C-tbl-stripe } else { white },
  ..cells,
)

#let ref-entry(num, body) = {
  grid(columns: (1.8em, 1fr), gutter: 0pt, align(right)[[#num]], h(0.5em) + body)
  v(0.3em)
}

// ---- title block --------------------------------------------------------------
#align(center)[
  #v(0.3em)
  #text(size: 18pt, weight: "bold")[Asteroid Deflection in the Earth-Moon System: Orbital Requirements and Two Intervention Mechanisms]
  #v(0.4em)
  #text(size: 16pt)[PC3246: Astrophysics I #sym.dot.c Project Report]
  #v(0.5em)
  #text(size: 14pt)[Soham Bhar #h(0.6em)  #h(1.4em) Christopher Julian Lee Yung #h(0.6em)]
  #v(0.3em)
  #text(size: 14pt)[13 November 2026]
  #v(0.7em)
  #line(length: 100%, stroke: 0.8pt)
]

#v(0.6em)

#show outline.entry: it => text(size: 11pt, weight: "bold", fill: C-toc-entry)[#it]
#align(center)[
  #outline(title: [#text(size: 16pt, weight: "bold", fill: C-toc-title)[Contents] #v(0.7em)],
           indent: 1.4em, depth: 2)
]


#pagebreak()
#rect(width: 100%, inset: 10pt, radius: 4pt, fill: C-abs-bg, stroke: 0.5pt + C-abs-border)[
  #align(center)[#text(weight: "bold", size: 13pt)[Abstract]]
  #v(0.25em)
  #text(size: 10pt)[
  This project quantifies the velocity change required to prevent a predicted asteroid impact with Earth
  and whether either of two intervention mechanisms can supply it. A three-dimensional Newtonian model of
  the Sun, the Earth, Moon and an asteroid was integrated numerically, with the Earth-Moon barycentre
  following a circular heliocentric orbit. Earth's centre is displaced from this barycentre by 4671 km, or
  $0.733 R_E$. In a Sun-only validation test, relative errors in energy and angular momentum over five years were
  $1.6 times 10^(-9)$ and $7.9 times 10^(-10)$ respectively. The constructed reference trajectory passes 30.49 km from
  Earth's centre. At an encounter speed of 8.059 #box[km s$""^(-1)$] gravitational focusing enlarges the
  capture radius to 10,899 km, or 1.711 Earth radii. However, the approximate focusing-based screen underestimated
  the required velocity perturbations by a factor of approximately 1.322, so the reported thresholds were determined
  from directly integrated closest approaches. The minimum velocity perturbation falls from 90.12 #box[cm s$""^(-1)$]
  at three months of warning to 4.01 #box[cm s$""^(-1)$] at four years, following a fitted
  power law of $t^(-0.972)$ against the impulsive prediction of $t^(-1)$. The Moon displaces the
  target by three quarters of an Earth radius yet changes the requirement by at most
  1.8 per cent, and rebuilding the scenario across eight lunar phases spreads it by
  only 6.4 per cent. Translating the requirement into hardware gives a kinetic impactor
  of 321 tonnes at six months, approximately 554 times the 0.58 tonne
  DART spacecraft. A one-dimensional thermal model of laser ablation was validated against the
  analytic semi-infinite slab solution to a maximum relative error of 0.0125 per cent. The model predicts a momentum coupling coefficient
  of 36.2~#box[µN W$""^(-1)$] at an incident intensity of $10^7$ #box[W m$""^(-2)$], within the published range of
  10 to 100 #box[µN W$""^(-1)$]. Under a simplified rotation duty factor of 0.00106, a 7.85 MW beam delivers 0.013 #box[cm s$""^(-1)$]
  over six months, short by a factor of 1213. The results are sensitive to the simplified treatment of rotation and illumination.
  ]
]

#pagebreak()

= Background and Objectives

== The underlying physics

Asteroid impacts are among the few natural hazards that may be prevented through sufficiently early intervention.
Deflection exploits the fact that a small velocity change applied early grows into a large
displacement by the time of the predicted encounter. For an impulsive perturbation, the along-track displacement
accumulates approximately linearly in the remaining time, so the required velocity change scales as
the inverse of the warning time. This makes warning time an important factor in determining the required intervention.

However, two features complicate the geometry. First, Earth's gravity bends an approaching trajectory
inward, so the body need not be aimed at the geometric disc to strike. The relevant target is the
capture radius
$ b_"cap" = R_E sqrt(1 + v_"esc"^2 / v_oo^2) $ <eq:bcap>
where $R_E$ is Earth's radius, $v_"esc" = 11.19$ #box[km s$""^(-1)$] is the escape speed at Earth's
surface, and $v_oo$ is the asteroid's speed relative to Earth far from the encounter. Second, a
deflection can change the asteroid's arrival time, altering the encounter geometry as the perturbation increases.

We investigated two methods of delivering momentum. A kinetic impactor transfers its momentum, typically through
a spacecraft collision, and the resulting ejecta, represented by the momentum enhancement factor $beta$ defined
through
$ M_A Delta v = beta m_I v_I $ <eq:beta>
with $M_A$ the asteroid mass, $m_I$ and $v_I$ the impactor mass and relative impact speed, and
$beta = 1$ meaning no ejecta contribution. NASA's Double Asteroid Redirection Test (DART) measured
$beta approx 3.6$ by striking Dimorphos, the smaller member of the two-asteroid system Dimorphos
and Didymos, and shortening its orbital period about Didymos by roughly 33 minutes [1]
[2]. Laser ablation instead heats the surface until material evaporates, and the escaping vapour
carries momentum away, producing a recoil on the asteroid. Its efficiency is described by the momentum coupling coefficient $C_m$,
defined as the recoil force per unit incident laser power.

The two differ in how their efficiency is established. $beta$ is a property of the asteroid
rather than of the spacecraft, and has been measured for one body.
$C_m$ follows from conductivity, latent heat, and surface temperature, so this project computes it.

== Objectives

Following the project proposal, the objectives were to

+ Determine the minimum velocity perturbation $Delta v_min$ required to convert an Earth-impacting
  trajectory into a non-impacting one, and quantify its dependence on warning time;
+ Translate that requirement into kinetic impactor mass using published values of $beta$;
+ Compute the momentum coupling coefficient for laser ablation from a thermophysical model, validate the numerical heat solver against an analytical solution, and compare the predicted coupling with published measurements;
+ Compare the physical requirements of the two mechanisms using a common orbital-deflection requirement.

= Theoretical Basis of the Method

== Orbital model

The asteroid state is represented as the six-component vector $(bold(r), bold(v))$ in a heliocentric inertial
frame. The Earth-Moon #emph[barycentre] follows a circular orbit of radius 1 AU in the ecliptic plane, while
the asteroid experiences gravitational attraction from the Sun, Earth, and Moon:
$ dot.double(bold(r)) = -mu_dot.o bold(r)/abs(bold(r))^3
  - mu_plus.o (bold(r) - bold(r)_plus.o)/abs(bold(r) - bold(r)_plus.o)^3
  - mu_"M" (bold(r) - bold(r)_"M")/abs(bold(r) - bold(r)_"M")^3 $ <eq:eom>
where $mu_dot.o$, $mu_plus.o$, and $mu_"M"$ are the gravitational parameters of the Sun,
the Earth, and the Moon, and $bold(r)_plus.o$ and $bold(r)_"M"$ are their positions.

Earth and the Moon orbit the barycentre with a period of 27.284 days. Earth's displacement from the barycentre is
$a_"M" M_"M" slash (M_plus.o + M_"M") = 4671$ km, or $0.733 R_E$, so
Earth's centre is displaced from the smooth heliocentric path by up to three quarters of its own
radius at a speed of 12.45 #box[m s$""^(-1)$]. The lunar orbit is taken as circular, inclined
5.145 degrees to the ecliptic, with the phase at $t = 0$ a free parameter of the scenario.
Modelling Earth on the smooth path instead of accounting for its motion around the barycentre neglects
this 4671 km displacement.

@eq:eom is integrated with an adaptive Runge-Kutta scheme (DOP853) at a relative
tolerance of $10^(-10)$, with the step reduced to 600 s within three days of the encounter, since a
step sized for a five-year cruise cannot resolve a flyby lasting hours. The 600 s step also
resolves the lunar orbit many thousand times per revolution, so adding the Moon costs one extra
inverse-square term per evaluation and no reduction in step size. The scenario is specified by the impact epoch and approach direction, and the
impacting trajectory is constructed backwards from that condition, which is what makes warning
times of months to years accessible.

The deflection threshold is found in two stages. A cheap screen reduces each trajectory to the
impact parameter $b$ of its incoming asymptote, evaluated one day before the encounter, and
compares it with $b_"cap"$. The screen ranks candidate directions in the radial, transverse, and
normal (RTN) frame and brackets the answer, but does not set it, because it proved biased
(Section 3.1(e)). The threshold is the smallest $Delta v$ among the tested RTN directions whose numerically integrated closest
approach exceeds $R_E$, obtained by root-finding on the integrated trajectory.

== Thermal model, and why one dimension

#text(weight: "bold")[Dimensionality.] The surface is modelled as a one-dimensional column in
depth. Each layer is taken to be uniform in the two lateral directions, so the computational domain
is a single line running from the surface into the body, and the only spatial coordinate is the
depth $z$. The model therefore represents a one-dimensional depth-wise column beneath the illuminated
surface, with lateral temperature variations neglected.

The justification is a separation of scales. Lateral heat flow matters only if the illuminated spot
is comparable in size to the distance heat travels during the exposure. The thermal diffusion depth
is $sqrt(kappa t)$, which for the diffusivity $kappa = 8.23 times 10^(-7)$ m$""^2$s$""^(-1)$ used
here and an exposure of 2 s is 1.28 mm. The spot diameter is 1 m, larger by a factor of about 780.
Lateral conduction is therefore neglected over the short exposure considered, reducing the problem to
one spatial dimension. The approximation would fail for a spot of millimetre scale or for
exposures long enough that $sqrt(kappa t)$ approached the spot size.

Within the column the temperature obeys
$ (partial T)/(partial t) = kappa (partial^2 T)/(partial z^2), quad kappa = k/(rho c_p) $ <eq:heat>
The optical absorption depth is of order a micrometre, far smaller than any resolved length, so the
beam enters through the surface boundary condition rather than as a volumetric source. That
condition balances the absorbed flux against re-emission and the latent heat carried away by
evaporating material,
$ -k (partial T)/(partial z) bar_(z=0) = (1 - R_s) I(t) - epsilon sigma (T_s^4 - T_"sp"^4) - dot(m)'' L_v $ <eq:bc>
Re-emission is a significant energy loss. At 3000 K, the term $sigma T^4$ reaches
4.59 M#box[W m$""^(-2)$], so a beam must supply at least that much merely to hold the surface at the
boiling point. For the adopted emissivity of 0.90, this becomes 4.13 M#box[W m$""^(-2)$], even before accounting for
evaporation and conduction.

The evaporated mass flux is not imposed at a threshold temperature. It follows from Hertz-Knudsen
evaporation into vacuum with a Clausius-Clapeyron vapour pressure,
$ dot(m)'' = lambda_e p_v (T_s) sqrt(mu_m/(2 pi k_B T_s)), quad
  p_v (T) = p_"ref" exp[-(L_v mu_m)/k_B (1/T - 1/T_b)] $ <eq:hk>
so ablation switches itself on smoothly as the surface heats rather than at a temperature chosen
by hand. The escaping vapour carries momentum,
giving a recoil pressure and hence the coupling coefficient
$ C_m = eta dot(m)'' u_"exh" slash I, quad u_"exh" = sqrt(gamma k_B T_s slash mu_m) $ <eq:cm>
All symbols are defined in @tab:symbols. @eq:heat is solved by the method of lines on a uniform
depth grid, with the surface treated as a half-cell node, and integrated with an implicit
backward-differentiation scheme. An explicit scheme is not viable since the stability limit
$Delta t < Delta z^2 slash 2 kappa$ gives $Delta t approx 10^(-7)$ s at the resolution required
near the surface.

#figure(
  tbl(4,
    [*Symbol*], [*Meaning*], [*Value used*], [*Unit*],
    [$k$, $rho$, $c_p$], [conductivity, bulk density, specific heat capacity],
      [2.0, 2700, 900], [W m$""^(-1)$K$""^(-1)$, kg m$""^(-3)$, J kg$""^(-1)$K$""^(-1)$],
    [$kappa$], [thermal diffusivity $k slash rho c_p$], [$8.23 times 10^(-7)$], [m$""^2$ s$""^(-1)$],
    [$R_s$, $epsilon$], [surface reflectivity, emissivity], [0.15, 0.90], [-],
    [$sigma$], [Stefan-Boltzmann constant], [$5.670 times 10^(-8)$], [#box[W m$""^(-2)$]K$""^(-4)$],
    [$T_s$, $T_"sp"$], [surface and sink temperature], [solved, 3], [K],
    [$L_v$], [latent heat of vaporisation], [$6.0 times 10^6$], [J kg$""^(-1)$],
    [$T_b$, $p_"ref"$], [boiling point and its reference pressure], [3000, 101325], [K, Pa],
    [$mu_m$], [molecular mass (SiO#sub[2])], [$9.98 times 10^(-26)$], [kg],
    [$lambda_e$, $eta$, $gamma$], [evaporation coefficient, plume geometry factor,
      vapour ratio of specific heats], [1.0, 0.5, 1.2], [-],
    [$I$], [incident beam intensity], [$10^7$], [#box[W m$""^(-2)$]],
  ),
  caption: [*Thermophysical symbols and adopted values.* Silicate properties are representative
  rather than measured. $lambda_e$ and $eta$ are order-unity factors that scale $C_m$ linearly and
  are the dominant systematic uncertainty in the micro model.],
) <tab:symbols>

== Coupling the two models

The thermal model hands the orbital model a single number. Thrust is $C_m P_"incident"$ for incident
laser power $P_"incident"$, and the estimated velocity change accumulated over an engagement is
$ Delta v approx integral eta_"duty" C_m P_"incident" slash M_A dif t $ <eq:dv>
where $eta_"duty"$ is an assumed effective illumination factor based on the exposure time of a rotating
surface element. Inverting @eq:dv against $Delta v_min (t_"warn")$ gives the estimated beam power required.
However, this approximation does not yet account for transient heating of successive surface patches
or changes in recoil direction during rotation.

= Results and Discussion

== Orbital deflection requirement

*Results.* Integrating a Sun-only circular orbit for five years conserves specific energy to a
maximum relative error of $1.6 times 10^(-9)$ and specific angular momentum to
$7.9 times 10^(-10)$. The constructed reference trajectory
reaches a closest approach of 30.49 km from Earth's centre, confirming an impact. The
encounter speed is $v_oo = 8.059$ #box[km s$""^(-1)$], which by @eq:bcap gives
$b_"cap" = 10,899$ km, or 1.711 Earth radii. The minimum perturbations are listed in @tab:dvmin and plotted in @fig:dvmin(a).

#figure(
  tbl(6,
    [*Warning* (yr)], [$Delta v_min$ (#box[cm s$""^(-1)$])], [*Earth only* (#box[cm s$""^(-1)$])],
    [*Optimal RTN direction*], [*Impactor* (t)], [*Beam power* (MW)],
    [0.25], [90.12], [88.98], [$(-0.71, -0.71, 0)$], [1840], [$1.1 times 10^5$],
    [0.50], [15.73], [15.52], [$(0, -1, 0)$], [321], [$9.5 times 10^3$],
    [1.00], [20.68], [20.46], [$(-0.71, -0.71, 0)$], [422], [$1.3 times 10^4$],
    [2.00], [5.49], [5.39], [$(0, -1, 0)$], [112], [$3.3 times 10^3$],
    [3.00], [7.50], [7.39], [$(0, -1, 0)$], [153], [$4.5 times 10^3$],
    [4.00], [4.01], [4.01], [$(0, -1, 0)$], [82], [$2.4 times 10^3$],
  ),
  caption: [*Deflection requirement and the hardware it implies.* Perturbations are the directly
  integrated thresholds, not the screened values. The Earth-only column repeats the calculation
  with the Moon removed and the scenario rebuilt, and differs by at most
  1.8 per cent. Impactor masses assume
  $beta = 3$ and $v_I = 6$ #box[km s$""^(-1)$] against a 150 m, 2600 kg m$""^(-3)$ body of mass
  $3.68 times 10^10$ kg. Beam powers assume $C_m = 36.2$ #box[µN W$""^(-1)$] and a duty cycle of
  0.00106.],
) <tab:dvmin>

*Discussion.* #text(weight: "bold")[(a) Scaling with warning time.] Fitting a power law to the six
points gives $Delta v_min prop t_"warn"^(-0.972)$, in agreement with the impulsive prediction of
$t^(-1)$. The requirement falls by a factor of 22 between three months and four years of warning,
exceeding the improvements considered in our intervention models.

#text(weight: "bold")[(b) Why the points scatter about the trend.] The sequence is not monotonic,
with 15.73 #box[cm s$""^(-1)$] at six months against 20.68 #box[cm s$""^(-1)$] at one year. This may reflect
changes in orbital phase rather than a simple numerical trend. An along-track perturbation changes the semi-major axis and therefore the
orbital period, so it shifts the arrival phase as well as the position. The closest-approach distance may
consequently cross the collision threshold more than once as $Delta v$ increases, and the smallest crossing
depends on where the shifted arrival falls relative to Earth. The search was written to return the
first crossing for this reason, since a bracket that merely doubles its upper bound returns an
arbitrary root rather than the minimum.

#text(weight: "bold")[(c) Optimal direction.] The best direction is retrograde along-track at four
of the six warning times, and intermediate between retrograde and inward-radial at the other two
(@fig:dvmin(b)). Retrograde perturbations can change the asteroid's orbital period and arrival time, making
them effective for the encounter considered. The two exceptions are the same two warning times at which the requirement sits
above the fitted trend, consistent with the phase argument in (b).

#text(weight: "bold")[(d) Gravitational focusing.] In the idealised two-body approximation,
gravitational focusing increases the critical incoming impact parameter from $R_E$ to $b_"cap" = 1.711 R_E$,
approximately 71 per cent larger than Earth's radius.
@fig:enc shows the encounter for a deflection applied two years ahead, with the undeflected path
reaching 1255 km from Earth's centre and the deflected path clearing the surface at
6628 km.

#text(weight: "bold")[(e) The analytic screen is biased by a constant factor.] The
impact-parameter criterion of @eq:bcap underestimates every threshold in @tab:dvmin by
$1.322 plus.minus 0.001$, consistently across all six warning times. At the screened answer for
two years of warning, 4.08 #box[cm s$""^(-1)$], direct integration placed the asteroid 4210 km from
Earth's centre, still inside the planet. @eq:bcap assumes an idealised two-body hyperbolic encounter,
whereas the simulated trajectory is influenced by both solar and terrestrial gravity. 

#text(weight: "bold")[(f) The Moon moves the target but not the requirement.] Earth's centre
is displaced from the smooth heliocentric path by up to 4671 km, which is $0.733 R_E$, so a model
that ignores the Moon cannot say whether a given asteroid strikes. Holding the asteroid's orbit
fixed and switching the Moon on changes the closest approach by several thousand kilometres and
turns impacts into misses. The deflection #emph[requirement] is almost untouched, however. Rebuilding
the scenario at each of eight lunar phases so that every case is a genuine impact gives thresholds
spanning 5.27 to 5.62 #box[cm s$""^(-1)$] at two years of warning, a spread of 6.4 per
cent about the mean (@fig:phase). Removing the Moon entirely and rebuilding again shifts the
thresholds by at most 1.8 per cent (@tab:dvmin). The requirement is set by
the heliocentric geometry, which the lunar wobble barely perturbs, whereas the impact prediction is
set by where Earth's centre actually is, which the wobble dominates. 

*Conclusion.* The minimum deflection falls from 90.12 #box[cm s$""^(-1)$] at three months to
4.01 #box[cm s$""^(-1)$] at four years, scaling as $t^(-0.972)$.

== Kinetic impactor requirement

*Results.* Applying @eq:beta with $beta = 3$, $v_I = 6$ #box[km s$""^(-1)$], and a 150 m body of mass
$3.68 times 10^10$ kg gives the impactor masses in @tab:dvmin and @fig:req(a). Six months of
warning requires 321 tonnes, and four years requires 82 tonnes.

*Discussion.* The most favourable case is 141 times the 0.58 tonne DART
spacecraft, and the six-month case is 554 times. DART was demonstrating momentum transfer on a small secondary body
rather than deflecting an Earth impactor, so the comparison sets scale rather than condemning the
method. Since $m_I prop 1 slash beta$, even an optimistic $beta = 5$ reduces the requirement by 40 per cent,
against the factor of 22 available from warning time.

*Conclusion.* A kinetic deflection of this body needs 82 to
1840 tonnes of impactor depending on warning time, two to three orders of magnitude above DART.

== Laser ablation

*Results.* With re-emission and evaporation disabled, the solver reproduces the analytic
constant-flux semi-infinite slab solution
$ T_s (t) = T_0 + (2 F) / k sqrt(kappa t slash pi) $ <eq:slab>
in which $T_0$ is the initial uniform temperature, $F = (1 - R_s) I$ is the absorbed flux, $k$ is
the thermal conductivity, and $kappa$ is the thermal diffusivity. The maximum relative error is
0.0125 per cent (@fig:abl(a)). With the full physics restored, the equilibrium surface temperature
rises from 1926 K at $10^6$ #box[W m$""^(-2)$] to 2916 K at $3 times 10^8$ #box[W m$""^(-2)$], and the coupling
coefficient rises from 6.98 to 48.6 #box[µN W$""^(-1)$] (@fig:abl(b)). At the adopted operating point of
$10^7$ #box[W m$""^(-2)$] the model gives $T_s = 2335$ K and $C_m = 36.2$ #box[µN W$""^(-1)$].

*Discussion.* #text(weight: "bold")[(a) Comparison with the literature.] The computed coupling
coefficient of 36.2~#box[µN W$""^(-1)$] lies inside the published range of 10 to 100 #box[µN W$""^(-1)$] for
laser ablation of solids in vacuum [3]. This agreement provides a plausibility check, although it does not
constitute validation against matched experimental conditions.

#text(weight: "bold")[(b) Saturation rather than a maximum.] $C_m$ rises and then
flattens near 49~#box[µN W$""^(-1)$]. At high intensity, most absorbed power goes
into latent heat, so $dot(m)'' approx (1 - R_s) I slash L_v$ and @eq:cm
approaches $eta (1 - R_s) u_"exh" slash L_v$. The computed value approaches
49.3 #box[µN W$""^(-1)$] over the investigated intensity range.
Measured coupling coefficients can instead decrease at high intensity
because the ablated vapour ionises and shields the surface from the beam.
That mechanism is absent from this model, so the predicted saturation
should not be extrapolated beyond the investigated intensity range.

#text(weight: "bold")[(c) Rotation and Illumination dominate.] The balance in @eq:bc
determines the thrust while the surface is illuminated, but not its
time-averaged value. A 7.85 MW beam on a 0.785 m$""^2$ spot produces
285 N of recoil under the adopted conditions. For a one-metre spot
on a rotating 150 m asteroid, an individual surface patch is illuminated
for approximately 22.9 s per six-hour rotation, corresponding to a
duty factor of 0.00106.

Applying this factor to the recoil gives a mean acceleration of
$8.2 times 10^(-12)$ #box[m s$""^(-2)$] and a velocity change of
0.013 #box[cm s$""^(-1)$] over six months, compared with the required
15.73 #box[cm s$""^(-1)$]. The resulting shortfall is a factor of
1213 under this approximation. However, a continuously operating
laser may illuminate successive surface patches, so the patch duty
factor does not necessarily represent the asteroid's overall thrust
duty cycle. A more detailed treatment of rotation-dependent heating
and recoil is therefore required.

*Conclusion.* The thermal solver reproduces the analytic conduction
limit to 0.0125 per cent and predicts $C_m = 36.2$
#box[µN W$""^(-1)$], within the published range. Under the adopted
rotation duty-cycle approximation, the laser-induced deflection falls
short of the required value by a factor of 1213.

= Overall Discussion

== Summary of results

@tab:summary collects the validation quantities and the headline results of both models.

#figure(
  tbl(3,
    [*Quantity*], [*Result*], [*Comparison*],
    [Energy conservation, 5 yr], [$1.6 times 10^(-9)$], [-],
    [Angular momentum conservation, 5 yr], [$7.9 times 10^(-10)$], [-],
    [Closest approach of reference trajectory], [30.49 km], [$lt.eq R_E = 6371$ km, impact],
    [Capture radius $b_"cap"$], [10,899 km], [$1.711 R_E$],
    [Earth offset from barycentre], [4671 km], [$0.733 R_E$],
    [Spread of $Delta v_min$ over lunar phase], [6.4 %], [8 phases, 2 yr warning],
    [$Delta v_min$ scaling], [$t_"warn"^(-0.972)$], [impulsive theory $t^(-1)$],
    [$Delta v_min$ at 0.5 yr], [15.73 #box[cm s$""^(-1)$]], [Earth-only: 15.52 #box[cm s$""^(-1)$]],
    [Impactor mass at 0.5 yr], [321 t], [554 $times$ DART (0.58 t)],
    [Thermal solver validation], [0.0125 %], [analytic slab, @eq:slab],
    [$C_m$ at $10^7$ #box[W m$""^(-2)$]], [36.2~#box[µN W$""^(-1)$]], [published 10 to 100 #box[µN W$""^(-1)$]],
    [Laser $Delta v$ in 0.5 yr], [0.013 #box[cm s$""^(-1)$]], [1213 $times$ short of requirement],
  ),
  caption: [*Consolidated results.* Validation quantities are relative errors.],
) <tab:summary>




== Limitations and sources of uncertainty

#text(weight: "bold")[1\. Order-unity factors in the ablation chain.] The evaporation coefficient
$lambda_e$ and the plume geometry factor $eta$ both scale $C_m$ linearly and were taken as 1.0 and
0.5. Together they could plausibly move $C_m$ by a factor of two in either direction. These are
significant uncertainties in the thermal model and affect the predicted momentum-coupling coefficient,
although they do not resolve the uncertainty associated with the rotational duty-cycle approximation.

#text(weight: "bold")[2\. The duty-cycle treatment is first order.] Reducing the mean thrust by
$eta_"duty"$ assumes that the illumination fraction of an individual surface patch represents the asteroid's
effective thrust duty cycle. However, successive patches may enter the beam as the asteroid rotates,
and their heating and recoil have not been resolved. The current estimate therefore remains preliminary,
and the true deflection could differ substantially from the calculated value.

#text(weight: "bold")[3\. Neglected dynamics and keyholes.] Earth's orbital eccentricity of
0.0167 is not modelled. The barycentre follows a circular orbit, introducing additional uncertainty in the
encounter speed and gravitational-focusing estimate. The other planets and solar radiation pressure are absent.

#text(weight: "bold")[4\. Representative rather than measured properties.] The values in
@tab:symbols are typical silicate properties, not measurements of a particular asteroid.
Conductivity alone differs by three orders of magnitude between intact rock and porous regolith.


= The Project Journey

Our initial implementation encountered several numerical and modelling problems, which led us to
revise the simulation and its assumptions.

#text(weight: "bold")[The initial scenario was unsuitable.] The first working
model placed the asteroid $10^9$ m from Earth and integrated for thirty days. That is 0.67 Earth
Hill radii, inside Earth's sphere of influence, so what was being modelled was a geocentric flyby
rather than a heliocentric deflection. The initial results scaled as $t^(-0.69)$ rather than $t^(-1)$,
with required perturbations of 69 to 289 m s$""^(-1)$ over warning times of days. Rebuilding the scenario so that it was
specified by the impact epoch, and constructing the trajectory backwards from it, moved the results
into the #box[cm s$""^(-1)$] range where deflection is actually discussed. This was a major correction to the orbital model.

#text(weight: "bold")[Three numerical failures in the trajectory construction.] Back-propagating
from Earth's centre is singular, because the $1 slash abs(bold(r) - bold(r)_plus.o)^3$ term
diverges, and the integrator failed outright. Moving the aim point to Earth's surface fixed that
but exposed a second problem: switching Earth's gravity off during the cruise, which had seemed a
harmless simplification, displaced the trajectory by about $7 times 10^5$ km over five years.
Neglecting Earth's gravity during the five-year propagation produced a substantial trajectory
discrepancy in our constructed scenario. The third problem arose when correcting the trajectory using
a shooting method. Correcting the trajectory by shooting on the closest-approach miss vector diverged
every time, because that vector is perpendicular to the relative velocity by construction, so the
resulting Jacobian was rank-deficient, preventing the Newton correction from converging reliably. The eventual solution
avoided shooting altogether by splitting the back-propagation at a pre-encounter epoch.

#text(weight: "bold")[Direct integration revealed an error in the approximate screening method.]
Reducing each trajectory to an impact parameter made the deflection search about twenty times
faster, and it was adopted on the strength of that. Checking one case against direct integration
showed that at its own threshold for two years of warning the asteroid still passed 4210 km from
Earth's centre, which is an impact. The criterion was understating every requirement by a factor
of 1.322. Because that bias is almost exactly constant it was invisible in the shape of the
results, and the approximate method still reproduced a similar warning-time scaling. 

#text(weight: "bold")[Adding the Moon answered a different question than expected.] The Moon was
added because Earth's displacement from the Earth-Moon barycentre, 4671 km, is three quarters of
Earth's radius and therefore looked like a first-order term. Switching it on while holding the
asteroid fixed confirmed that: the closest approach moved by thousands of kilometres and some
cases turned from impact to miss. Rebuilding the scenario so that each lunar phase produced a
genuine impact removed almost all of that. The requirement changed by at most 1.8 per
cent, and the spread across eight phases was 6.4 per cent. The Moon can substantially affect whether
a particular trajectory strikes Earth, while having a smaller influence on the required deflection in
the scenarios tested. This distinction helped clarify the Moon's role in the orbital model.


#text(weight: "bold")[What went well.] Benchmarking the orbital integrator against a Kepler orbit and
the thermal solver against the analytical semi-infinite slab solution helped identify numerical errors
before interpreting the results, and the same habit applied to the deflection
search caught the bias above. Coupling the two models through the single number
$C_m$ let the orbital and thermal work proceed independently, which suited a two-person split.

#text(weight: "bold")[What we would do differently.] The rotation-dependent laser study remained incomplete
because revising the orbital scenario required more time than anticipated. Although the solver supports
time-dependent laser input, further simulations are needed to assess repeated surface heating and the resulting recoil.

= Conclusion

The project established a computational framework for estimating asteroid deflection requirements and comparing
two intervention mechanisms. The minimum deflection for an Earth-impacting asteroid falls from
90.12 #box[cm s$""^(-1)$] at three months of warning to 4.01 #box[cm s$""^(-1)$] at four years, scaling as
$t_"warn"^(-0.972)$ against the impulsive prediction of $t^(-1)$, with gravitational focusing
giving an approximate capture radius of 1.711 Earth radii at an encounter speed of 8.059 #box[km s$""^(-1)$]. Translating
that requirement into hardware gives a kinetic impactor of 321 tonnes at six months, and a thermal
solver benchmarked against an analytical solution to 0.0125 per cent gives a modelled coupling coefficient of
36.2~#box[µN W$""^(-1)$], inside the published range, from which a 7.85 MW laser delivers 0.013
#box[cm s$""^(-1)$] in six months. The analytic focusing criterion was found to understate every threshold by a
factor of 1.322, so all reported requirements come from direct integration. Modelling the Moon
explicitly displaces Earth's centre by 0.733 Earth radii but alters the requirement by at
most 1.8 per cent.

As anticipated in the proposal, the negative result is the informative one. Under the simplified rotational
duty-cycle approximation of 0.00106, the predicted laser deflection falls short by a factor of 1213. Further modelling
of illumination and recoil is needed to assess this result. Overall, the results highlight the importance of early detection,
which substantially reduces the required intervention for the scenarios computed, while identifying areas that need
further investigation.

#pagebreak()

= References

#set par(hanging-indent: 1.5em)

#ref-entry(1)[
  Thomas, C. A. et al. (2023). Orbital period change of Dimorphos due to the DART kinetic impact.
  #emph[Nature] *616*, 448-451.
]

#ref-entry(2)[
  Cheng, A. F. et al. (2023). Momentum transfer from the DART mission kinetic impact on asteroid
  Dimorphos. #emph[Nature] *616*, 457-460.
]

#ref-entry(3)[
  Phipps, C. R. et al. (2010). Review: Laser-ablation propulsion.
  #emph[Journal of Propulsion and Power] *26*(4), 609-637.
]

#ref-entry(4)[
  Housen, K. R. and Holsapple, K. A. (2011). Ejecta from impact craters. #emph[Icarus] *211*(1),
  856-875.
]

#ref-entry(5)[
  Virtanen, P. et al. (2020). SciPy 1.0: fundamental algorithms for scientific computing in Python.
  #emph[Nature Methods] *17*, 261-272.
]

#ref-entry(6)[
  NASA Jet Propulsion Laboratory. #emph[Small-Body Database and Horizons System].
  https://ssd.jpl.nasa.gov
]

#set par(hanging-indent: 0em)

= AI Usage Declaration

AI was used to assist in the preparation of this project. Claude was used to write and debug
the Python implementation of both models, including the trajectory construction, the deflection
search, and the implicit thermal solver, and to diagnose the numerical failures described in
Section 5. It was also used to generate the Typst template used to typeset this
document. The choice of
scenario, the physical model, the interpretation of the results and the conclusions are our own.

#pagebreak()

#heading(numbering: none)[Appendix A: Figures]

#figure(
  image("figs/A1_dvmin.png", width: 96%),
  caption: [*Deflection requirement against warning time.* *(a)* The minimum perturbation falls
  from 90.12 to 4.01 #box[cm s$""^(-1)$] between three months and four years, following
  $t_"warn"^(-0.972)$ against the $t^(-1)$ reference. The impact-parameter screen, shown for
  comparison, has the right slope but is low by a constant factor of 1.322. The scatter about the
  trend is the arrival-phase effect of Section 3.1(b), not numerical noise. *(b)* The optimal
  direction is retrograde along-track ($-90 degree$) at four of six warning times, and intermediate
  between retrograde and inward-radial ($-135 degree$) at the two that sit above the trend.],
) <fig:dvmin>

#figure(
  image("figs/A2_ablation.png", width: 96%),
  caption: [*Thermal model validation and output.* *(a)* With evaporation and re-emission
  disabled, the solver reproduces the analytic semi-infinite slab solution of @eq:slab to a maximum
  relative error of 0.0125 per cent. *(b)* The computed coupling coefficient reaches
  36.2~#box[µN W$""^(-1)$] at the adopted $10^7$ #box[W m$""^(-2)$] operating point and saturates near
  49~#box[µN W$""^(-1)$], inside the published 10 to 100 #box[µN W$""^(-1)$] band. The plateau is the
  analytic limit $eta u_"exh" slash L_v$, approached once essentially all absorbed power goes
  into latent heat.],
) <fig:abl>

#figure(
  image("figs/A3_requirements.png", width: 96%),
  caption: [*Hardware implied by the deflection requirement.* *(a)* Required kinetic impactor mass
  against warning time, for $beta = 3$ and $v_I = 6$ #box[km s$""^(-1)$], compared with the 0.58 tonne
  DART spacecraft. Even four years of warning requires 82 tonnes, 141 times DART. *(b)* Beam power
  required for laser ablation at $C_m = 36.2$ #box[µN W$""^(-1)$] and a duty cycle of 0.00106, against
  the 100 kW scale of current spacecraft power systems. The gap is three to six orders of
  magnitude.],
) <fig:req>

#figure(
  image("figs/A4_encounter.png", width: 96%),
  caption: [*The encounter, in Earth-centred coordinates, for a deflection applied two years before
  impact.* *(a)* The undeflected trajectory reaches 1255 km from Earth's centre and strikes the
  planet, while a perturbation of 5.50 #box[cm s$""^(-1)$], two per cent above threshold, clears the
  surface at 6628 km. The shaded disc is Earth itself. *(b)* Geocentric separation against time on
  a logarithmic scale, with Earth's radius marked. This pair is the direct check that the screened
  criterion failed, and every threshold quoted in @tab:dvmin is set by this calculation.],
) <fig:enc>

#figure(
  image("figs/A5_phase.png", width: 96%),
  caption: [*The Moon moves the target, not the requirement.* *(a)* Minimum deflection against
  lunar phase at two years of warning, with the impactor rebuilt at each phase so that every case
  is a genuine Earth impact. The thresholds span 5.27 to 5.62 #box[cm s$""^(-1)$], a
  spread of 6.4 per cent. *(b)* The reconstructed baseline closest approach at each
  phase, confirming that all eight are impacts rather than near misses.],
) <fig:phase>

