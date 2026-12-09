#set page(paper: "a4", margin: 2cm, numbering: "1")
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true, leading: 0.7em)
#set heading(numbering: "1.")

#align(center)[#text(size: 15pt, weight: "bold")[Where every uncertainty in the report comes from]]
#v(0.5em)

= The only two things that were actually measured

Everything in the report is built from two readings, and only these two carry a raw uncertainty.

*The ring count,* $sigma_N = 0.5$. You can resolve a whole ring and you can see a half ring, so the
smallest division you can read is half a ring. Half of that division is the reading uncertainty, so
$sigma_N = 0.5$ rings. This is a resolution estimate, not a statistical one, so it does not shrink
if you repeat the reading.

*The coil current,* $sigma_I = 0.005$ A. The multimeter resolves 0.01 A, and half the least count is
0.005 A, by the same argument.

Every other uncertainty in the report is one of these two pushed through a formula. The rule for
doing that is

$ sigma_q^2 = sum_i ((partial q) / (partial x_i))^2 sigma_(x_i)^2, $

which says: for each input, multiply its uncertainty by how strongly $q$ responds to it, then add
those contributions as squares. Squares, because independent errors are as likely to cancel as to
reinforce, so they grow like a random walk rather than piling up.

= Step 1: the fringe change $n$

This is the one place where iron and nickel differ, and it is bookkeeping, not physics.

*Iron and copper, $sigma_n = 0.71$.* For these two the total ring count was read at each current,
and the quantity wanted is the change from zero current, $n = N(I) - N(0)$. Two separate readings go
in, each with $sigma_N = 0.5$. Both derivatives are $plus.minus 1$, so

$ sigma_n = sqrt(1^2 dot 0.5^2 + (-1)^2 dot 0.5^2) = 0.5 sqrt(2) = 0.7071 arrow.r 0.71. $

*Nickel, $sigma_n = 0.50$.* Here the fringe changes were tallied at the centre of the pattern as
they went past, so $n$ is one reading rather than a difference of two, and it keeps the raw
$sigma_N = 0.50$.

The reference point at zero current is the definition of zero in both cases, so it carries no
uncertainty. That is why the first error bar in every plot has zero length.

= Step 2: the length change $Delta l$

From $Delta l = n lambda slash 2$, the fringe quantum is

$ lambda / 2 = (632.8 "nm") / 2 = 316.4 "nm" = 0.3164 " µm". $

The wavelength is the only other input, and it is negligible: the adopted vacuum wavelength of an
uncalibrated HeNe laser has a relative uncertainty of $1.5 times 10^(-6)$, about ten thousand times
smaller than $sigma_n slash n$. So $lambda$ is treated as exact and

$ sigma_(Delta l) = (lambda / 2) sigma_n. $

Iron and copper: $0.3164 times 0.7071 = 0.2237 arrow.r 0.22$ µm. #h(1em)
Nickel: $0.3164 times 0.5 = 0.1582 arrow.r 0.16$ µm.

Because $sigma_n$ is the same at every current within a run, so is $sigma_(Delta l)$. That is why
the tables put the uncertainty in the column header instead of repeating it on every row.

= Step 3: the strain $Delta l slash l$

Divide by the rod length $l = 0.150$ m. The strain per fringe is

$ (lambda slash 2) / l = (316.4 times 10^(-9)) / 0.150 = 2.109 times 10^(-6). $

The rod length carries no uncertainty, for a reason worth being clear about in a viva: it was never
measured. The manual *defines* the strain as $Delta l$ divided by 0.150 m, so within that definition
the number is exact. The problem with $l$ is not that it is uncertain but that it is the *wrong*
length, since the field does not act over all of it. That is a systematic, handled separately in
Section 5 below, and it is not in the error bars.

So the relative uncertainty is just the relative uncertainty of the count,

$ (sigma_(Delta l \/ l)) / (Delta l \/ l) = (sigma_n) / (|n|), $

and in absolute terms:

Iron and copper: $2.109 times 0.7071 = 1.4915 arrow.r 1.49$, in units of $10^(-6)$. #h(1em)
Nickel: $2.109 times 0.5 = 1.0547 arrow.r 1.05$.

= Step 4: the field $H_m$

$H_m = N I slash sqrt(l_s^2 + 4 r^2)$ is a constant times $I$, with the constant

$ N / sqrt(l_s^2 + 4 r^2) = 1200 / sqrt(0.060^2 + 4 (0.024)^2) = 1.5617 times 10^4 " A m"^(-1) " per A". $

Since that is the derivative $partial H_m slash partial I$, and $I$ is the only input,

$ sigma_(H_m) = 1.5617 times 10^4 times 0.005 = 78 " A m"^(-1), $

the same at every current. In the units used in the tables that is $plus.minus 0.078$ in
$10^3$ A m#super[-1], and $plus.minus 0.01$ in $10^4$ A m#super[-1]. As a fraction it is worst at the
lowest current, 8% at 0.06 A, and 0.13% at the top of the range. It is never the limiting term.

= Step 5: the blank correction

Read this section knowing that the report *adopts the uncorrected values*. The blank correction
below is computed and reported beside them, because transferring one rod's drift to another is not
secure enough to fold into the result. The arithmetic is here because the corrected numbers appear
in the tables and you need to be able to defend them.

The copper blank measures the thermal drift, $3.00 plus.minus 0.71$ fringes in the lengthening
sense. It is combined with each rod according to whether that rod moved the same way or the opposite
way.

Iron lengthens, like the blank, so part of its 8 fringes was drift and the drift is *subtracted*:
$8.00 - 3.00 = 5.00$. Nickel shortens, against the blank, so the drift was masking part of nickel's
signal and is *added*: $7.00 + 3.00 = 10.00$.

Either way the operation is a sum or difference with both derivatives equal to $plus.minus 1$, so
the uncertainties combine in quadrature:

$ sigma_(n_c) = sqrt(sigma_n^2 + sigma_"blank"^2). $

Iron: $sqrt(0.7071^2 + 0.7071^2) = 1.0000 arrow.r 1.00$ fringes, giving $1.00 times 2.109 = 2.109
arrow.r 2.11$ in $10^(-6)$. #h(0.5em)
Nickel: $sqrt(0.5^2 + 0.7071^2) = 0.8660 arrow.r 0.87$ fringes, giving $0.866 times 2.109 = 1.8267
arrow.r 1.83$.

A caveat worth having ready: quadrature assumes the two are independent. They were separate runs, so
that is reasonable, but if the same drift affected both in the same way they would be correlated and
the quoted figure would be slightly too large.

*The same correction at every reading.* The blank was recorded at twelve currents, so it can be
interpolated linearly in current and subtracted from each reading rather than only at the endpoint.
Two points about that are worth having ready. First, the interpolation imposes no model: for the
blank $n slash I^2$ falls from 0.69 to 0.21 across the range, so the drift does *not* follow the
$I^2 R$ of Joule heating, because it depends on how long the coil has been on rather than on the
current alone. Second, the uncertainty does not improve. Strict propagation through an interpolation
between two readings would give $sigma_"blank"$ as low as 0.61, since averaging two numbers beats
one, but the two bracketing readings of a drift quantised to whole fringes are not independent
samples of it, so $sigma_"blank" = 0.71$ is kept throughout. The endpoints are unaffected either
way, because the blank is flat at $+3.0$ fringes from 3.20 A to 3.78 A.

*Why the correction is not adopted.* Drift accumulates with time energised, and the logged dwell
schedule gives 590 s for the copper and nickel runs but only 500 s for the shorter iron run. The
blank therefore over-corrects iron by roughly 15% of its own drift, which would place iron nearer
$+11.5 times 10^(-6)$ and 4.5 standard deviations below $lambda_100$ instead of 5.0. If asked why
the uncorrected values are the headline ones, this is the answer.

= Step 6: the ratio of the two strains

For a quotient the partial derivatives give the fractional form, so relative uncertainties combine
rather than absolute ones:

$ R = s_"Fe" / s_"Ni", quad (sigma_R) / R = sqrt(((sigma_"Fe") / s_"Fe")^2 + ((sigma_"Ni") / s_"Ni")^2). $

With the corrected values $10.55 plus.minus 2.11$ and $21.09 plus.minus 1.83$:

$ R = 5.00 / 10.00 = 0.5000, quad (sigma_R) / R = sqrt((1.00 / 5.00)^2 + (0.866 / 10.00)^2) =
sqrt(0.200^2 + 0.0866^2) = 0.2179, $

so $sigma_R = 0.5000 times 0.2179 = 0.1090 arrow.r 0.11$, and the ratio is $0.50 plus.minus 0.11$.
It is cleanest to do this in fringes rather than in strain, because the factor $2.109 times 10^(-6)$
per fringe is common to both and cancels in the quotient.

The same arithmetic on the uncorrected values $16.87 plus.minus 1.49$ and $14.77 plus.minus 1.05$
gives $1.14 plus.minus 0.13$.

Note the difference between the two cases: for a *sum or difference* the absolute uncertainties add
in quadrature, and for a *product or quotient* the relative ones do. Mixing these up is a standard
trap.

= Step 7: how the sigma counts were worked out

A quoted number of standard deviations is just the gap divided by the uncertainty on the gap. Each
one in the report:

#table(columns: 3, stroke: 0.4pt, inset: 4pt,
  [*Statement*], [*Arithmetic*], [*Result*],
  [Nickel below $|lambda_s|$, adopted], [$(33.3 - 14.77) slash 1.05$], [17.6],
  [Iron below $lambda_100$, adopted], [$(21.0 - 16.87) slash 1.49$], [2.8],
  [Nickel below $|lambda_s|$, corrected], [$(33.3 - 21.09) slash 1.83$], [6.7],
  [Iron below $lambda_100$, corrected], [$(21.0 - 10.55) slash 2.11$], [5.0],
  [Iron magnitude vs $|lambda_s|$], [$(10.55 - 9.33) slash 2.11$], [0.6],
  [Adopted ratio vs $lambda_100 slash lambda_s$], [$(1.1422 - 0.6306) slash 0.1295$], [4.0],
  [Corrected ratio vs $lambda_100 slash lambda_s$], [$(0.6306 - 0.5002) slash 0.1091$], [1.2],
  [Fractions disagree, adopted], [$(0.803 - 0.444) slash 0.0776$], [4.6],
  [Fractions agree, corrected], [$(0.633 - 0.502) slash 0.1145$], [1.1],
  [Iron expansion is real], [$16.87 slash 1.49$], [11],
  [Iron low field contraction], [$1.0 slash 0.7071$], [1.4],
  [Copper blank is non zero], [$3.00 slash 0.7071$], [4.2],
)

The last three are the useful ones to be able to explain. The 11 says the high field expansion of
iron is unambiguous. The 1.4 says the low field contraction is not: it is smaller than one and a
half times its own uncertainty, which is why the report calls it a hint and brackets the sense
change rather than locating it. The 4.2 says the copper drift is real and not itself noise, which is
what justifies correcting for it at all.

= What the error bars do *not* contain

This is the most important section for a viva, because the error bars look small and the
discrepancies look large.

The bars carry the counting uncertainty and nothing else. Three larger effects are deliberately left
out because they could not be quantified from the data:

+ *The effective magnetised length.* The Hall probe shows the applied field falling by a factor of
  4.7 along the coil axis, measured with the rod removed, so the strain should be divided by the
  magnetised length, not by 0.150 m. This can only
  make the true strain larger, so it is a one sided systematic. Quantifying it would need a field
  profile at several currents and more positions, which was not taken, so it appears nowhere in the
  bars.
+ *Incomplete saturation.* $lambda_s$ is defined at full magnetisation and neither run reaches a
  plateau, so the measurement is a point on the $lambda(H)$ curve below the limit. Also one sided
  and also downward.
+ *The whole of the thermal drift.* The adopted values carry no blank correction at all, so the
  entire drift, 38% of iron's signal and 43% of nickel's, sits outside the error bars. The
  corrected values reported beside them remove most of it but rest on transferring copper's drift to
  a run of different length.

That is why nickel sits 17.6 standard deviations from the accepted value, and still 6.7 once the
drift is removed, without the measurement being wrong. The right reading of a large sigma count is that the error budget is incomplete, not
that the physics disagrees. Ranked by size the terms are: thermal drift (38% of iron's signal
and 43% of nickel's, measured by the blank but not folded into the adopted values), effective
magnetised length, incomplete saturation, the reference value for iron, fringe counting, and finally
the coil current.

= On significant figures

The uncertainties in the tables are quoted to three figures, which is more than convention allows.
The usual rule is one significant figure on the uncertainty, or two if the leading digit is 1, with
the value rounded to match. By that rule the final nickel result would be written

$ Delta l slash l = (-21 plus.minus 2) times 10^(-6). $

The report keeps the extra digits inside the tables because every uncertainty there is an exact
multiple of the same constant, $2.109 times 10^(-6)$ per fringe, and rounding each one separately
would hide where they came from. If asked to state a final answer, round it.
