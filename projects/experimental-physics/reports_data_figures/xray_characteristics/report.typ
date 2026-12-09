// ─────────────────────────────────────────────────────────────────────────────
//  X-Ray Characteristics and Interactions with Matter
//  Lab report — Soham Bhar
//  Compile from the project root:   typst compile REPORT.typ
// ─────────────────────────────────────────────────────────────────────────────

#set document(title: "X-Ray Characteristics and Interactions with Matter", author: "Soham Bhar")

#set page(
  paper: "a4",
  margin: (top: 1.5cm, bottom: 1.5cm, left: 1.5cm, right: 1.5cm),
  numbering: "1",
)

#set text(font: "New Computer Modern", size: 12pt)
#set par(justify: true, leading: 0.80em)
#set heading(numbering: "1.1")
#set math.equation(numbering: "(1)", supplement: "Equation")

#let C-toc-title    = rgb("#0000ff")
#let C-toc-entry    = rgb("#000080")
#let C-abs-bg       = rgb("#f0fdf4")
#let C-abs-border   = rgb("#000000")
#let C-tbl-header   = luma(210)
#let C-tbl-stripe   = luma(245)

#show figure.caption: set text(size: 9.5pt)

#let tbl(cols, align: center + horizon, ..cells) = {
  set par(justify: false)
  table(
    columns: cols, stroke: 0.5pt, inset: 5pt, align: align,
    fill: (col, row) => if row == 0 { C-tbl-header }
                        else if calc.odd(row) { C-tbl-stripe } else { white },
    ..cells,
  )
}

#let ref-entry(num, body) = {
  grid(columns: (1.8em, 1fr), gutter: 0pt, align(right)[[#num]], h(0.5em) + body)
  v(0.3em)
}

#let hd(x) = text(weight: "bold")[#x]

// ─────────────────────────────────────────────────────────────────────────────
#align(center)[
  #v(0.5em)
  #text(size: 24pt, weight: "bold")[X-Ray Characteristics and\ Interactions with Matter]
  #v(0.4em)
  #text(size: 18pt)[PC3193: Experimental Physics]
  #v(0.3em)
  #text(size: 16pt)[Soham Bhar #h(1em) Student ID:]
  #v(0.3em)
  #text(size: 16pt)[#datetime.today().display("[month repr:long] [day], [year]")]
  #v(0.8em)
  #line(length: 100%, stroke: 0.8pt)
]
#v(1.0em)

#show outline.entry: it => text(size: 11pt, weight: "bold", fill: C-toc-entry)[#it]
#align(center)[
  #outline(
    title: [#text(size: 16pt, weight: "bold", fill: C-toc-title)[Contents] #v(0.6em)],
    indent: 1.4em, depth: 2,
  )
]

#v(1.0em)

#rect(width: 100%, inset: 10pt, radius: 4pt,
      fill: C-abs-bg, stroke: 0.5pt + C-abs-border)[
  #align(center)[#text(weight: "bold", size: 13pt)[Abstract]]
  #v(0.2em)
  #text(size: 10.5pt)[
    This experiment uses a NaCl (001) monocrystal and a Geiger-Müller counter in the Bragg
    configuration to study both the emission spectrum of a molybdenum X-ray tube and the absorption
    of that radiation in matter. In Experiment 1(i), diffractometry of the NaCl crystal is
    used to determine its (200) lattice plane spacing from six Bragg reflections corresponding to
    the Mo $K_alpha$ and $K_beta$ characteristic lines across three diffraction orders. In
    Experiment 1(ii), the bremsstrahlung continuum produced at ten accelerating voltages ($18$ kV
    to $35$ kV) is analysed to determine the short-wavelength limit $lambda_min$, from which
    Planck's constant $h$ is derived via the Duane-Hunt relation. In Experiment 2, transmission
    spectra of Zr, Mo, Ag and In foils are used to locate the four K absorption edges, from which
    the Rydberg constant $R$ and the screening coefficient $sigma_K$ are obtained through Moseley's
    law. Results are compared with accepted literature values. The experimental lattice plane
    spacing was found to be $281.70 plus.minus 0.11$ pm (literature $282.01$ pm), which improves to
    $281.97 plus.minus 0.37$ pm once a goniometer zero offset is solved for simultaneously.
    Planck's constant was determined to be $(6.702 plus.minus 0.042) times 10^(-34)$ J·s
    (literature $6.62607015 times 10^(-34)$ J·s), and the Rydberg constant was determined to be
    $(1.0816 plus.minus 0.0058) times 10^7$ m#super[-1] (literature
    $1.0974 times 10^7$ m#super[-1]) with the screening coefficient $sigma_K = 3.22 plus.minus 0.11$. 
  ]
]

#v(0.8em)

// ─────────────────────────────────────────────────────────────────────────────
= Background and Objectives
// ─────────────────────────────────────────────────────────────────────────────

== The Underlying Physics

The emission spectrum of an X-ray tube and the absorption of that radiation in matter are governed
by the energy of a single photon, measured two different ways. The short-wavelength limit of the emitted continuum fixes
Planck's constant, and the absorption edges of four metal foils fix the Rydberg constant.

=== X-ray generation

Electrons from a heated cathode are accelerated through a high voltage $U$ and strike a molybdenum
anode. Two processes produce radiation.

*Bremsstrahlung.* An electron decelerating in the Coulomb field of a nucleus radiates a photon. The
energy lost in a single encounter may be any fraction of the electron's kinetic energy $e U$, so
the spectrum is continuous. Its upper energy limit, equivalently its minimum wavelength
$lambda_min$, corresponds to an electron losing all its kinetic energy at once. With

$ E = h nu = (h c) / lambda $ <eq:photon>

this limiting case of @eq:photon gives

$ e U = (h c) / lambda_min $ <eq:dh>

*Characteristic radiation.* An incident electron carrying more than the Mo K-shell binding energy
of $20.0$ keV can eject a K electron. An outer electron then fills the vacancy and emits a photon
of the transition energy. The anode therefore superimposes two sharp lines on the continuum, $K_alpha$ at
$71.07$ pm and $K_beta$ at $63.23$ pm [5]. The $K_alpha$ line is itself a doublet, $K_(alpha 1)$ at $70.93$ pm and $K_(alpha 2)$ at
$71.36$ pm, but their $0.43$ pm separation lies well inside the $1.95$ pm instrumental linewidth
measured from the $K_alpha$ peak, so the doublet is unresolved here and the $2:1$
intensity-weighted mean is used. Below $20$ kV neither line is excited and the spectrum is pure
bremsstrahlung.

=== Bragg diffraction at a monocrystal

X-ray wavelengths are comparable to the spacing of atomic planes, so a crystal acts as a
three-dimensional diffraction grating. Waves reflected from successive planes separated by $d$
travel a path difference $2 d sin theta$, where $theta$ is the glancing angle (@fig:bragg).
Constructive interference gives Bragg's law,

$ n lambda = 2 d sin theta $ <eq:bragg>

with $n = 1, 2, 3, dots$ the diffraction order. The goniometer drives the crystal to $theta$ and
the counter tube to $2 theta$, so one angular scan is a wavelength scan. For the NaCl (001)
substrate the relevant planes are the (200) set, $d = 282.01$ pm [1].

#figure(
  image("images/XRD_concept_fixed.jpeg", width: 52%),
  caption: [*Bragg reflection at a monocrystal.* The counter tube turns at twice the crystal angle,
    so the detector always sits on the specular direction. ],
) <fig:bragg>

@eq:bragg is the instrument's calibration. It converts every measured angle in this report into a
wavelength, and it is why one apparatus serves both halves of the experiment.

=== The Duane-Hunt relation

Rearranging @eq:dh gives the result Duane and Hunt reported in 1915 [3], that the limit wavelength
is inversely proportional to the tube voltage,

$ lambda_min = (h c) / e dot 1/U = A / U $ <eq:duanehunt>

The constant $A = h c \/ e$ contains Planck's constant alongside two quantities that are exact by
definition in the SI, so the slope of $lambda_min$ against $1 \/ U$ determines $h$. @eq:duanehunt
also forces the line through the origin, which makes the intercept of an unconstrained fit a direct
test for systematic offsets in $lambda_min$.

=== Absorption of X-rays and the K edge

A beam of intensity $R_0$ crossing an attenuator (Mo, In, Zr, Ag foils in this experiment) of thickness $t$ and linear absorption coefficient
$mu$ emerges with intensity

$ R = R_0 e^(- mu t), quad T = R / R_0 $ <eq:beer>

Where T represents the transmission fraction. Absorption here is dominated by photoionisation, which can eject an electron from a shell only when
the photon energy exceeds that shell's binding energy. As the wavelength falls through

$ lambda_K = (h c) / E_K $ <eq:kedge>

the K shell becomes accessible, $mu$ in @eq:beer jumps, and the transmission (T) drops abruptly. That
discontinuity is the K absorption edge and its position measures $E_K$ directly.

=== Moseley's law and the Rydberg constant

Moseley found in 1913 [4] that K-edge wavelengths follow

$ sqrt(1 / lambda_K) = sqrt(R) dot (Z - sigma_K) $ <eq:moseley>

with $Z$ the atomic number, $R$ the Rydberg constant and $sigma_K$ a screening coefficient. The
remaining electrons screen part of the nuclear charge, so the ejected K electron sees an effective
charge $(Z - sigma_K) e$ and the binding energy takes the Bohr form
$E_K = h c R (Z - sigma_K)^2$. Over the narrow range $Z = 40$ to $50$ used here $sigma_K$ is
essentially independent of $Z$, so @eq:moseley is a straight line $y = a Z + b$ in
$y = sqrt(1 \/ lambda_K)$, from which

$ R = a^2, quad sigma_K = - b / a $ <eq:rydberg>

== Objectives

1. Determine the Bragg reflections of NaCl (001) and from them the experimental (200) lattice plane
   spacing, for comparison with the literature value.
2. Determine $lambda_min$ as a function of tube voltage and examine the repeatability of each
   measurement.
3. Evaluate the Duane-Hunt relation and determine Planck's constant with its uncertainty.
4. Measure the K absorption edges of Zr, Mo, Ag and In.
5. Verify Moseley's law and determine the Rydberg constant and screening coefficient with their
   uncertainties.



// ─────────────────────────────────────────────────────────────────────────────
= Experimental Setup and Procedure
// ─────────────────────────────────────────────────────────────────────────────

== Apparatus

 Components are numbered in @fig:setup and listed in @tab:apparatus on the next page.

#figure(
  grid(
    // column ratio 1.6:1 matches the two aspect ratios (1.55 and 0.97), so the two
    // large photographs come out the same height without being cropped
    columns: (1.6fr, 1fr), gutter: 8pt, row-gutter: 8pt,
    image("images/full_setup.jpg", width: 92%),
    image("images/goniometer_assembly.jpg", width: 92%),
    grid.cell(colspan: 2)[
      #grid(
        columns: (1fr, 1fr), gutter: 12pt,
        align(right + horizon, image("images/xray-tube.jpg", height: 4.7cm)),
        align(left + horizon, image("images/filters.jpg", height: 3.7cm)),
      )
    ],
  ),
  caption: [*The apparatus, numbered as in @tab:apparatus.* Top left: the complete unit, with the
    control panel (1), tube chamber (2) and experiment chamber (3). Specific components are listed in the table.],
) <fig:setup>

#figure(
  tbl((auto, 0.24fr, 0.60fr), align: left + horizon,
    hd[No.], hd[Component], hd[Description],
    [1], [Control panel],
    [Sets tube high voltage, emission current, angular limits, step width and dwell time.],
    [2], [Tube chamber], [Houses the X-ray tube, interlocked to the sliding door.],
    [3], [Experiment chamber], [Houses the goniometer, target stage and counter tube.],
    [4], [Collimator], [Defines the beam towards the target, $s_1 approx 5$ cm to the target arm.],
    [5], [NaCl (001) monocrystal],
    [Rock-salt structure, (200) spacing $d = 282.01$ pm. Hygroscopic and fragile, handled with
     powder-free gloves by the short faces only.],
    [6], [End-window counter tube],
    [Geiger-Müller counter, $s_2 approx 5$ to $6$ cm from the target arm. Returns a counting rate
     in s#super[-1] at each angular step.],
    [7], [Goniometer target arm],
    [Stepper-driven and $2 theta$ coupled, so the counter tube turns at twice the target angle.],
    [8], [Molybdenum X-ray tube],
    [Heated cathode, Mo anode ($Z = 42$). Emits $K_alpha$ (71.07 pm) and $K_beta$ (63.23 pm) on a
     bremsstrahlung continuum. Operated at $U lt.eq 35$ kV, $I = 1.00$ mA.],
    [9], [Absorber foils],
    [Zr ($Z = 40$), Mo ($Z = 42$), Ag ($Z = 47$), In ($Z = 49$), mounted one at a time on the
     sensor seat in front of the counter tube.],
  ),
  caption: [Principal components of the experimental setup.],
) <tab:apparatus>

== Procedure

The general procedure followed the lab manual [1]. Only the settings used and the deliberate
deviations are recorded here. Crystal calibration was run and adopted at the start of each session.

*NaCl (001) survey scans.* $U = 35$ kV, $I = 1.00$ mA, $Delta t = 2$ s per step,
$Delta beta = 0.1 degree$, three repeat scans. The range was $2.5 degree$ to $26.0 degree$ rather
than the manual's $3 degree$ to $23 degree$. All six reflections lie inside the manual's range as
well, but the third-order $K_alpha$ at $22.2 degree$ sits only $0.8 degree$ from its upper limit,
too close for the peak to be read against measured background on both sides. Widening the scan at
both ends puts every peak on a baseline that was actually recorded, which matters most at the
highest angle, where @eq:bragg is least sensitive to angular error and $d$ is therefore determined
most sharply.

*Voltage series.* $I = 1.00$ mA and $Delta beta = 0.1 degree$ at every voltage, two repeat scans
each. Dwell times and ranges are given in @tab:voltages. Two voltages below the manual's range, $18$ kV and
$20$ kV, were added. 
At $18$ kV the tube sits below the Mo K-excitation
threshold so the onset is measured on a continuum free of characteristic lines.

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto, auto),
    hd[$U$ / kV], [18], [20], [22], [24], [26], [28], [30 to 35],
    hd[$Delta t$ / s], [20], [20], [20], [20], [20], [20], [10],
    hd[range / deg], [4.5 to 8.0], [4.5 to 8.0], [4.5 to 7.8], [4.0 to 7.8], [4.0 to 7.7],
      [4.0 to 7.7], [3.0 to 8.0],
  ),
  caption: [Settings for the voltage series, two scans at each voltage. The $22$ kV range is the
    overlap of two scans recorded over slightly different intervals.],
) <tab:voltages>


*Transmission measurements.* $U = 35$ kV, $I = 1.00$ mA, $Delta beta = 0.1 degree$, range
$3.8 degree$ to $8.0 degree$, which brackets all four K edges. Mo and Ag were recorded at
$Delta t = 5$ s against the mean of three $5$ s reference scans. Three changes were made after the
first set of measurements. The dwell time for Zr and In was doubled to $10$ s, because In transmits
only 1 to 10% here and at $5$ s the points below its edge carried too few counts to place
it. The In foil was remounted and rescanned, its first three scans having disagreed with one
another far beyond counting statistics. Two further reference scans were taken at $10$ s, one
immediately before the In scans and one after them immediately before the Zr scans. Each foil is divided by the reference recorded
next to it in time rather than by one common reference.

== Treatment of uncertainties

Uncertainties are instrumental, propagated in quadrature through @eq:quad. For
$Q = f(x_1, x_2, dots)$,

$ (Delta Q)^2 = sum_i ((partial f) / (partial x_i))^2 (Delta x_i)^2 $ <eq:quad>

Where the relation is a pure product, quotient or power, @eq:quad reduces to the relative form
$(Delta Q \/ Q)^2 = sum_i (alpha_i Delta x_i \/ x_i)^2$, and that form is used for
$h = A e \/ c$, for $R = a^2$ and for $y = lambda_K^(-1 \/ 2)$. It is not used for weighted sums,
for the $sin beta$ in Bragg's law, or for ratios of fitted parameters, where the covariance term
dominates. 

Two primary uncertainties enter, following the treatment used for the preceding diffraction
experiment. For a measured peak the uncertainty is the standard deviation of the refined peak
angle over the repeat scans. For an extrapolated quantity it is the fit error of the straight line,
propagated from $"var"(m)$, $"var"(c)$ and $"cov"(m, c)$. Where a second straight line is then
fitted through several such extrapolated points, as @eq:duanehunt requires, the uncertainty on its
slope is taken from the scatter of those points about it whenever that scatter exceeds what their
individual fit errors predict.

The tube voltage
enters @eq:duanehunt directly, since $lambda_min = A \/ U$ gives
$Delta A \/ A = Delta U \/ U$. It is taken as exact here and revisited in @sec:limits. Planck's
constant, the elementary charge and the speed of light are exact by definition in the SI. 

// ─────────────────────────────────────────────────────────────────────────────
= Results

All angles were converted to wavelengths through @eq:bragg with the literature $d = 282.01$ pm, so
that the three results remain independent of one another.

== NaCl (200) lattice plane spacing (Exp 1(i))

Three survey scans were averaged point by point. Six reflections are resolved, the Mo $K_alpha$ and
$K_beta$ lines in orders $n = 1, 2, 3$ (@fig:survey). Peak angles were refined by parabolic
interpolation through the three points around each maximum. The uncertainty in each is the standard
deviation of that angle over the three scans, propagated through
$Delta d \/ d = cot beta dot Delta beta$ (@tab:bragg).

#figure(
  image("analysis/plots/exp1_bragg_spectrum.png", width: 82%),
  caption: [*NaCl (001) survey scan, mean of three scans at 35 kV.* All six reflections of the Mo
    $K_alpha$ and $K_beta$ lines are resolved across three diffraction orders on a logarithmic rate
    scale. Marked angles are the refined peak centres used in @tab:bragg.],
) <fig:survey>

#figure(
  tbl((auto, auto, auto, auto, auto, auto),
    hd[Line], hd[$n$], hd[$beta$ / deg], hd[$sigma(beta)$ / deg], hd[$d$ / pm], hd[Dev. / %],
    [$K_beta$],  [1], [6.443],  [0.0055], [281.73 $plus.minus$ 0.24], [-0.10],
    [$K_alpha$], [1], [7.260],  [0.0092], [281.22 $plus.minus$ 0.35], [-0.28],
    [$K_beta$],  [2], [12.970], [0.0065], [281.73 $plus.minus$ 0.14], [-0.10],
    [$K_alpha$], [2], [14.601], [0.0057], [281.95 $plus.minus$ 0.11], [-0.02],
    [$K_beta$],  [3], [19.677], [0.0162], [281.68 $plus.minus$ 0.22], [-0.12],
    [$K_alpha$], [3], [22.222], [0.0308], [281.89 $plus.minus$ 0.37], [-0.04],
    hd[Mean], [], [], [], hd[281.70 $plus.minus$ 0.11], hd[-0.11],
  ),
  caption: [Bragg reflections from NaCl (001), mean of three scans. Literature spacing
    $d = 282.01$ pm.],
) <tab:bragg>

The measured spacing is $bold(d = 281.70 plus.minus 0.11 "pm")$, 0.11% below the
literature value. Solving simultaneously for the spacing and a constant goniometer offset,

$ beta_"meas" = arcsin((n lambda_"lit") / (2 d)) + Delta beta_0 $ <eq:joint>

gives $d = 281.97 plus.minus 0.37$ pm with $Delta beta_0 = +0.0111 plus.minus 0.0142 degree$. The
offset is $0.8$ standard deviations from zero and the two fitted parameters are $97%$ correlated,
so this is a bound rather than a determination.

== The Duane-Hunt relation and Planck's constant (Exp 1(ii))

At each voltage the two repeat scans were averaged point by point and a background was taken as the
mean of the points lying at wavelengths shorter than the onset, where no bremsstrahlung can exist.
This is five points at every voltage except $28$ kV, where the scan began close enough to the onset
that only four are clean. A single least-squares line was then fitted to the rising edge, and
$lambda_min$ was obtained by extrapolating that line back to the background level, which is
equivalent to extrapolating the background-subtracted rate to zero.

The number of points fitted was chosen per voltage rather than held fixed. A point qualifies once
its net rate carries at least $50$ counts in the dwell time, which is about a $7 sigma$ detection
and so cannot be triggered by a background fluctuation. The uncertainty in $lambda_min$ is the fit error of that
straight line (@fig:onset, @tab:lambdamin). The ten spectra are shown together in @fig:overlay.

#figure(
  image("analysis/plots/exp1_onset_fits.png", width: 92%),
  caption: [*Bremsstrahlung onset at each of the ten tube voltages.* Blue shows the net counting rate
    after background subtraction.
    The onset moves to shorter wavelength as $U$ rises, as @eq:duanehunt requires.],
) <fig:onset>

#figure(
  image("analysis/plots/exp1_onset_overlay.png", width: 70%),
  caption: [*The same ten spectra overlaid, shaded by tube voltage.* The onset moves to shorter wavelength as $U$ rises, and the Mo $K_alpha$ and $K_beta$ lines at $71.07$ and $63.23$ pm are absent at $18$
    and $20$ kV but appear and grow above the $20.0$ keV K-excitation threshold. Triangles mark
    the fitted $lambda_min$.],
) <fig:overlay>

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto, auto, auto, auto, auto),
    hd[$U$ / kV], [18], [20], [22], [24], [26], [28], [30], [32], [34], [35],
    hd[$lambda_min$ / pm], [68.18], [61.51], [57.25], [52.42], [48.40], [44.35], [43.27],
      [40.45], [37.72], [36.52],
    hd[fit err / pm], [0.11], [0.11], [0.19], [0.25], [0.17], [0.16], [0.14], [0.18], [0.22],
      [0.14],
    hd[theory / pm], [68.88], [61.99], [56.36], [51.66], [47.69], [44.28], [41.33], [38.74],
      [36.47], [35.42],
    hd[Dev. / %], [-1.0], [-0.8], [+1.6], [+1.5], [+1.5], [+0.1], [+4.7], [+4.4], [+3.4], [+3.1],
  ),
  caption: [Limit wavelength against tube voltage. The theory row is $h c \/ e U$ with the exact SI
    values.],
) <tab:lambdamin>

Fitting $lambda_min = A \/ U$ through the origin, with the ten voltages weighted equally, gives
$A = 1254.0 plus.minus 7.9$ pm kV against the exact $h c \/ e = 1239.8$ pm kV, hence

$ h = A e / c = (6.702 plus.minus 0.042) times 10^(-34) " J s" $

which is 1.14% above the defined $6.62607015 times 10^(-34)$ J s. The quoted uncertainty is the
scatter of the ten points about the fitted line. Propagating the individual onset fit errors
instead gives $plus.minus 1.3$ pm kV, smaller by a factor of six. Releasing the intercept returns a slope of
$1163.7$ pm kV and an intercept of $+3.69$ pm (@fig:duanehunt).

#figure(
  image("analysis/plots/exp1_duane_hunt.png", width: 60%),
  caption: [*Duane-Hunt plot, $lambda_min$ against $1 \/ U$ for ten voltages.* The dashed line is
    the fit constrained through the origin as @eq:duanehunt requires, and the dotted line is the
    exact $h c \/ e$. Point labels give the tube voltage in kV.],
) <fig:duanehunt>

== K absorption edges, Moseley's law and the Rydberg constant (Exp 2)

Transmission spectra were formed through @eq:beer with each foil divided by the reference recorded
next to it in time. The K edge was taken as the half-height crossing of the transmission step,
located without prior knowledge of its position by finding the largest single step in $T$
(@fig:transmission). The uncertainty in each edge is the standard deviation over the repeat scans
of that foil (@tab:kedges).

#figure(
  image("analysis/plots/exp2_transmission.png", width: 92%),
  caption: [*Absorption in the four foils, one column per element.* Top: counting rate with the
    foil (blue) against the reference recorded next to it in time (grey dashed) on a logarithmic
    scale. The bottom row gives the transmission ratio, with the measured K edge (orange) at the
    half-height of the step and the literature edge (grey) for comparison.],
) <fig:transmission>

#figure(
  tbl((auto, auto, auto, auto, auto, auto, auto),
    hd[Foil], hd[$Z$], hd[$lambda_K$ / pm], hd[lit. / pm], hd[Dev. / pm], hd[$E_K$ / keV],
      hd[lit. / keV],
    [Zr], [40], [68.293 $plus.minus$ 0.010], [68.888], [-0.595], [18.155], [17.998],
    [Mo], [42], [61.399 $plus.minus$ 0.054], [61.995], [-0.596], [20.193], [19.999],
    [Ag], [47], [48.658 $plus.minus$ 0.044], [48.595], [+0.063], [25.481], [25.514],
    [In], [49], [43.859 $plus.minus$ 0.054], [44.375], [-0.516], [28.269], [27.940],
  ),
  caption: [K absorption edges of the four foils. Literature edges derived from the tabulated
    binding energies through @eq:kedge.],
) <tab:kedges>

A least-squares line of $sqrt(1 \/ lambda_K)$ against $Z$ has slope $a = 3288.7$ m#super[-1/2] and
intercept $b = -10602.1$ m#super[-1/2] with $R^2 = 0.9990$ (@fig:moseley). Through @eq:rydberg,

$ R = a^2 = (1.0816 plus.minus 0.0058) times 10^7 " m"^(-1), quad
  sigma_K = - b / a = 3.22 plus.minus 0.11 $

against $R_oo = 1.0974 times 10^7$ m#super[-1] [2], a discrepancy of 1.44%. Passing the four
literature edges through the same four-point fit returns $1.0836 times 10^7$ m#super[-1] and
$sigma_K = 3.41$.

#figure(
  image("analysis/plots/exp2_moseley.png", width: 58%),
  caption: [*Moseley plot, $sqrt(1 \/ lambda_K)$ against atomic number.* The four measured edges are
    linear in $Z$ with $R^2 = 0.9990$. The dotted line is the same four-point fit applied to the
    literature edges, which itself falls 1.25% below $R_oo$ and so sets what this
    four-foil measurement can return.],
) <fig:moseley>

// ─────────────────────────────────────────────────────────────────────────────
= Discussion
// ─────────────────────────────────────────────────────────────────────────────

== Summary of results

#figure(
  tbl((auto, auto, auto, auto, auto), align: left + horizon,
    hd[Quantity], hd[Experimental], hd[Literature], hd[Dev. / %], hd[Source],
    [NaCl (200) spacing $d$], [$281.70 plus.minus 0.11$ pm], [282.01 pm], [0.11], [Lab manual],
    [$d$, offset corrected], [$281.97 plus.minus 0.37$ pm], [282.01 pm], [0.01], [Lab manual],
    [Planck constant $h$], [$(6.702 plus.minus 0.042) times 10^(-34)$ J s],
      [$6.62607015 times 10^(-34)$ J s], [1.14], [SI, exact],
    [Rydberg constant $R$], [$(1.0816 plus.minus 0.0058) times 10^7$ m#super[-1]],
      [$1.0974 times 10^7$ m#super[-1]], [1.44], [CODATA 2022],
    [Screening coefficient $sigma_K$], [$3.22 plus.minus 0.11$], [3.41], [5.6], [Four-foil fit],
  ),
  caption: [All results against their accepted values.],
) <tab:summary>

== The lattice spacing and the goniometer offset

*(a) Comparison with the literature value.* The experimentally determined lattice plane spacing
($281.70$ pm) shows strong agreement with the literature value, with a discrepancy of 0.11%. All
six reflections appear within $0.025 degree$ of their predicted Bragg angles, a quarter of one
angular step, and every derived spacing falls within 0.3% of $282.01$ pm. The mean nonetheless
lies $2.9$ standard deviations below the literature value, and every one of the six values is low,
which random scatter alone would not produce.

*(b) Why the orders disagree.* Differentiating @eq:bragg gives
$Delta d \/ d = cot beta dot Delta beta$, so $cot beta$ is smaller at higher angles and the impact
of any angular uncertainty on the calculated spacing is reduced with it. The $K_alpha$ series
behaves accordingly, the $n = 2$ and $n = 3$ reflections giving $d$ within 0.05% while the first
order is low by 0.28%. 

*(c) The residual offset.* All six angles read high, by $+0.013 degree$ on average. A goniometer
zero error would shift every angle equally, while a genuine error in $d$ would shift them in
proportion to $tan beta$, so the two have different signatures. Regressing the residuals against
$beta$ and against $tan beta$ finds no trend either way, only $0.2$ standard deviations, and the
two emission lines agree on the shift to $0.3$ standard deviations, ruling out an error in one
tabulated wavelength, so a constant offset describes the data. It does not establish one. Over the
$6 degree$ to $22 degree$ span, $tan beta$ runs only from $0.11$ to $0.41$, too little variation to
tell the two apart against this scatter, and @eq:joint accordingly returns
$Delta beta_0 = +0.0111 plus.minus 0.0142 degree$ with $d$ and the offset $97%$ correlated. The
offset is bounded at about a tenth of an angular step, $0.1$ pm in wavelength, not measured.

== The bremsstrahlung onset and Planck's constant

*(a) What else changes with $U$.* Besides $lambda_min$, two further trends are observed. Firstly,
the continuum intensity rises steeply, with the peak net rate growing from $42$ s#super[-1] at
$18$ kV to $775$ s#super[-1] at $35$ kV.
Secondly, the wavelength of maximum intensity moves down together with
$lambda_min$, since the whole continuum is compressed towards shorter wavelengths as the available
electron energy rises. 

*(b) The non-zero intercept.* @eq:duanehunt admits no intercept, and yet the unconstrained fit
returns $+3.69$ pm. The residuals behind it are not a constant offset. They run $-0.70$ pm at
$18$ kV, through $+0.07$ pm at $28$ kV, to $+1.94$ pm at $30$ kV, so they change sign, and no
multiplicative error such as a mis-calibrated tube voltage can produce a sign change. What they do
track is the acquisition settings, the four voltages recorded at $10$ s dwell all being high by 3%
to 5% while the six recorded at $20$ s lie within 1.6%. Those two groups are also the two halves of the voltage range, so dwell time and voltage cannot be separated here. More telling still, at $18$
and $20$ kV the measured onset falls $0.70$ pm and $0.48$ pm short of $h c \/ e U$, a wavelength no
photon from this tube can have.  

*(c) Acceptability of $h$.* Propagating the individual onset fit errors into $A$ gives
$plus.minus 0.007 times 10^(-34)$ J s and places the result $10.8$ standard deviations from the
defined value. That is not a credible uncertainty, because it measures how tightly a few points
define each line and not whether the line reaches the true limit. The ten
points scatter about the fitted line by six times what those errors predict, so the uncertainty is
taken from that scatter instead, giving $plus.minus 0.042 times 10^(-34)$ J s. On this uncertainty the defined value lies $1.8$ standard deviations away, which is
acceptable.

== Absorption in the foils and the Rydberg constant

*(a) Changes in the measured intensities.* Indium
attenuates the beam most strongly, transmitting only a few per cent across the range, while
zirconium attenuates it least. Each foil shows a sharp recovery in transmitted intensity at its own
K edge, where the photon energy falls below the K binding energy and that absorption channel
closes. The zirconium foil is the clearest case. Its edge at
$17.998$ keV falls between the anode's $K_beta$ line at $19.61$ keV and its $K_alpha$ line at
$17.44$ keV, so $K_beta$ lies above the edge and is photoabsorbed while $K_alpha$ lies below it and
is not. The measured transmissions are $0.14$ at $K_beta$ against $0.62$ at $K_alpha$, one line
suppressed relative to the other by a factor of four and a half. 

*(b) Why three of the four edges read low.* Zirconium, molybdenum and indium are low by $0.60$,
$0.60$ and $0.52$ pm, while silver alone is high, by $0.06$ pm. In angle, through
$Delta lambda = 2 d cos beta dot Delta beta$, the three low edges correspond to $-0.061 degree$,
$-0.061 degree$ and $-0.053 degree$, agreeing to better than a tenth of an angular step, and silver
to $+0.006 degree$. That common shift cannot be the goniometer zero offset, which @eq:joint bounds at $+0.0111 plus.minus 0.0142 degree$, the opposite sign and four times smaller. One possible explanation is the resolution of the scan itself, the
half-height crossing being interpolated inside a single angular step across a feature the $1.95$ pm
instrumental linewidth smears over roughly two. Silver is left unaccounted for, and four foils are
too few to say which is the anomaly.

*(c) Acceptability of $R$.* The measured $R$ lies $2.7$ standard deviations below $R_oo$, and
$sigma_K$ lies $1.7$ standard deviations below the $3.41$ returned by the literature edges
themselves, so both are marginal rather than clearly inconsistent. Given the limitations of the experiment, chiefly the
four elements available for the fit and the possibility of damaged foils, the agreement is still
strong, and with $R^2 = 0.9990$ Moseley's law is verified. 



== The unifying picture

Every number in @tab:summary is a photon energy read through the same angular scale. @eq:bragg is
the one calibration common to all three, so an angular error enters all of them together and the
three results are not as independent as their separate uncertainties suggest.

Duane-Hunt reads the most energetic photon the tube can produce, set by the accelerating voltage
alone. Moseley reads the energy needed to remove a K electron, set by the nuclear charge of the
absorber. The Mo foil ties the two together. The same K-shell binding energy that puts its absorption edge
at $61.40$ pm in @tab:kedges, equivalent to $20.19$ keV, is the threshold that switches the anode's
characteristic lines on in @fig:overlay. 



== Sources of uncertainty and limitations <sec:limits>


1. *Goniometer zero-point offset*: As discussed previously.

2. *Bremsstrahlung onset ambiguity*: Unlike a sharp Bragg peak, the continuum limit must be
   inferred by linear extrapolation. The onset fit errors measure only how well 5-7 points define
   a line, not whether that extrapolation reaches the true limit, which the $+3.69$ pm intercept
   and the two forbidden low-voltage onsets both say it does not. This is why the uncertainty on
   $h$ comes from the scatter of the ten points instead. 

3. *Edge placement and the four-point fit*: Three of the four edges read low by $0.52$ to
   $0.60$ pm, a little over half of one angular step, which is the resolution at which the
   half-height crossing is interpolated. With four foils, and because $Z$ is almost symmetric
   about its mean, the two outer foils Zr and In each carry $1.7$ times the leverage of Mo or Ag
   on the fitted slope, so $R$ is set mostly by the two extremes.

4. *Tube voltage calibration*: This term was not propagated, but since $lambda_min = A \/ U$ gives
   $Delta A \/ A = Delta U \/ U$, a 1% error in the high-voltage calibration would be a 1% error in
   $h$, comparable to the whole discrepancy. 


   

5. *Experimental Limitations*: Ideally, all the scans for a particular experiment or subpart should be made with the same dwell time and with a lower angular step and the dwell time should be made as long as possible (till we see no significant benefit by increasing the dwell time). Additionally, more scans should be done for exp 1(ii) for each voltage to get more robust averages. These however, were not possible due to the time constraints. 

6. *Takeaway*: Thus the biggest contributors of uncertainty are the goniometer calibration, which
   affects all three results through @eq:bragg, and the onset extrapolation, which limits $h$
   alone. Other systematic errors are harder to estimate quantitatively, among
   them an offset in the sample-holder position, impurities or damage in the foils, and the
   background estimate itself.  

== Suggested improvements

Scanning the bremsstrahlung onset at $Delta beta = 0.05 degree$ over a narrow window around each
limit would place six to eight points on the linear flank instead of five, which is exactly what
the extrapolation is currently short of. Recording the whole series at a single dwell time would
break the confounding between dwell time and voltage, and establish whether the 3 percentage-point
step between the two groups in @tab:lambdamin is physical or an artefact of the acquisition
settings. Recording a reference scan immediately before and after every foil, rather than once per
block, would bound the tube drift. For $R$ (Exp 2) fixing the angular stepping at $0.02 degree$ through each edge alone would resolve the half-step displacement
that the present $0.1 degree$ step absorbs.

// ─────────────────────────────────────────────────────────────────────────────
= Conclusion
// ─────────────────────────────────────────────────────────────────────────────

The experimental objectives were successfully achieved. The NaCl (200) lattice plane spacing was
determined to be $281.70 plus.minus 0.11$ pm against the accepted $282.01$ pm, a discrepancy of
0.11%, with all six reflections across three diffraction orders confirming the identity of the
crystal. Planck's constant was determined to be $(6.702 plus.minus 0.042) times 10^(-34)$ J·s
from the Duane-Hunt relation across ten tube voltages, 1.14% above the defined value. The
proportionality $lambda_min prop 1 \/ U$ was itself confirmed, although the non-zero intercept of
the unconstrained fit identifies a systematic which the individual onset fit errors do not
capture. The four K absorption edges verify Moseley's law with $R^2 = 0.9990$ and give a Rydberg constant of
$(1.0816 plus.minus 0.0058) times 10^7$ m#super[-1] and a screening coefficient of
$3.22 plus.minus 0.11$.

All three results agree with their accepted values to better than 1.5%, and none of the three
agrees within one standard deviation of its own uncertainty, the lattice spacing lying $2.9$
standard deviations low, $h$ $1.8$ high and $R$ $2.7$ low. What limits this experiment is
therefore systematic and not statistical or random error. As predicted, the lattice spacing was measured with
higher accuracy than either of the other two constants, because a localized Bragg peak allows for
far more precise measurement than an extrapolated continuum limit or an absorption edge smeared
over the instrumental linewidth. 

// ─────────────────────────────────────────────────────────────────────────────
= References
// ─────────────────────────────────────────────────────────────────────────────

#set par(hanging-indent: 1.5em)

#ref-entry(1)[
  PC3193 Teaching Team. (2021). _X-Ray Characteristics and Interactions with Matter_
  (Lab Manual, 13 Aug 2021). National University of Singapore.
]
#ref-entry(2)[
  Tiesinga, E., Mohr, P. J., Newell, D. B., &
   Taylor, B. N. (2024). _CODATA recommended values of
  the fundamental physical constants: 2022_. National Institute of Standards and Technology.
  https://physics.nist.gov/cuu/Constants
]

#ref-entry(3)[
  Duane, W., & Hunt, F. L. (1915). On X-ray wave-lengths. _Physical Review_, 6(2), 166-172.
  https://doi.org/10.1103/PhysRev.6.166
]
#ref-entry(4)[
  Moseley, H. G. J. (1913). The high-frequency spectra of the elements. _Philosophical Magazine_,
  26(156), 1024-1034. https://doi.org/10.1080/14786441308635052
]
#ref-entry(5)[
  National Institute of Standards and Technology. _X-ray Transition Energies Database_.
  https://physics.nist.gov/PhysRefData/XrayTrans/ (accessed 18 October 2026).
]

#set par(hanging-indent: 0em)

// ─────────────────────────────────────────────────────────────────────────────
= AI Usage Declaration
// ─────────────────────────────────────────────────────────────────────────────

I declare that I have used AI in the preparation of this assignment. Claude (Anthropic) was used to
write the Python that parses the `.xry` instrument files, build the Excel workbooks in which the
arithmetic is laid out. It was also used to generate the Typst template that typesets this report. It was also used for troubleshooting when the analysis code or the typesetting failed.
All experimental parameters and measurements are my own, and I have written all the 
physical interpretation and conclusions presented in this report.
