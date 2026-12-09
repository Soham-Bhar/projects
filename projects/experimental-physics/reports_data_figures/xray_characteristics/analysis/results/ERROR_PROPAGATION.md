# Equations used to derive every result

Every equation in the analysis chain, in the order the scripts apply them, with the
partial derivative needed to propagate an instrumental uncertainty through it.

Symbols: β glancing angle, λ wavelength, d lattice plane spacing, R counting rate,
T transmission, U tube voltage, Z atomic number, Δt dwell time per step.

Quantities treated as **exact**: h, e, c (SI definitions since 2019), Z (integer),
Δt, and the literature Mo Kα/Kβ wavelengths used to calibrate d in Exp 1(i).

---

## 0. The shared instrument equation

Every angle in both experiments is converted to a wavelength by one equation, so one
angular uncertainty feeds every result.

| | Equation | Sensitivity |
|---|---|---|
| **(0.1)** | `λ = 2 d sin β` | `∂λ/∂β = 2 d cos β` |
| | | `∂λ/∂d = 2 sin β = λ/d` |

With d = 282.01 pm and β in the 3.7° to 22° range used here, `∂λ/∂β` is **9.1 to 9.8 pm
per degree**, i.e. almost constant. A convenient working number:

> **1 pm of wavelength ≈ 0.102° of glancing angle**, anywhere in either experiment.

The angular step is Δβ = 0.1°, so half a step is 0.05° ≈ **0.49 pm**.

---

## 1. Experiment 1(i): NaCl (200) spacing

| | Equation | Notes |
|---|---|---|
| **(1.1)** | `R̄(β) = (1/N) Σ Rᵢ(β)` | mean of N = 3 survey scans |
| **(1.2)** | `β_peak = βᵢ + ½·(y₋₁ − y₊₁)/(y₋₁ − 2y₀ + y₊₁)·Δβ` | three-point parabolic peak refinement; **this is the only place counting statistics enter the angle** |
| **(1.3)** | `d = n λ_lit / (2 sin β_peak)` | inverted form of (0.1); λ_lit exact |
| **(1.4)** | `d̄ = (1/6) Σ dⱼ` | mean over the six reflections |
| **(1.5)** | `discrepancy = \|d̄ − d_lit\| / d_lit × 100` | against 282.01 pm |

**Propagation through (1.3):**

```
∂d/∂β = − n λ_lit cos β / (2 sin²β) = − d cot β

δd / d = cot β · δβ        (δβ in radians)
```

The `cot β` factor is why the high-order reflections are the accurate ones. Per **0.01°**
of angular error:

| Reflection | β / deg | cot β · 0.01° | δd / pm |
|---|---|---|---|
| Kβ n=1 | 6.443 | 0.001546 | 0.43 |
| Kα n=1 | 7.260 | 0.001370 | 0.39 |
| Kβ n=2 | 12.970 | 0.000758 | 0.21 |
| Kα n=2 | 14.601 | 0.000670 | 0.19 |
| Kβ n=3 | 19.677 | 0.000488 | 0.14 |
| Kα n=3 | 22.222 | 0.000427 | 0.12 |

If the angular error is **common-mode** (a goniometer zero offset, same sign for all six),
the mean spacing moves by **0.247 pm per 0.01°**. If it is independent per reflection,
combine the six rows in quadrature and divide by 6.

---

## 2. Experiment 1(ii): Duane–Hunt and Planck's constant

| | Equation | Notes |
|---|---|---|
| **(2.1)** | `R̄(β) = (1/n) Σ Rᵢ(β)` | mean of n = 2 repeat scans |
| **(2.2)** | `b = (1/5) Σ_{i=1..5} R̄ᵢ` | background, first 5 points (below λ_min) |
| **(2.3)** | `R_net(λ) = R̄(λ) − b` | |
| **(2.4)** | `R_net > N_min / Δt`, N_min = 50 | selection rule, carries no uncertainty itself |
| **(2.5)** | `R_net = m λ + c` by OLS over the first 5 selected points | `m = [NΣλy − ΣλΣy] / [NΣλ² − (Σλ)²]`, `c = (Σy − mΣλ)/N` |
| **(2.6)** | `λ_min = − c / m` | x-intercept of (2.5) |
| **(2.7)** | `A = Σ(xᵢyᵢ) / Σ(xᵢ²)`, `x = 1/U`, `y = λ_min` | through-origin fit, as Duane–Hunt requires |
| **(2.8)** | `h = A · e / c` | A converted pm·kV → m·V by ×10⁻⁹ |
| **(2.9)** | `λ_min,theory = hc / (eU)` | comparison column only |
| **(2.10)** | unconstrained `λ_min = m′x + c′` | diagnostic; c′ ≠ 0 signals a systematic offset |

**Propagation through (2.6).** A goniometer error shifts every λᵢ in the fit window by
the same amount, so it shifts the intercept by exactly that amount:

```
δλ_min = 2 d cos β_onset · δβ ≈ 9.8 pm/deg × δβ
```

**Propagation through (2.7).** Treat the two cases separately, because they combine
differently:

```
common-mode (all λ_min shift together, correlated → add linearly):
    δA = δλ · Σx / Σx² = 24.47 kV · δλ        → δA/A = 1.95 % per pm

independent per-voltage scatter (→ add in quadrature):
    δA = δλ · √(Σx²) / Σx² = 7.93 kV · δλ     → δA/A = 0.63 % per pm
```

**Propagation through (2.8).** e and c are exact, so

```
δh / h = δA / A
```

**Tube voltage.** Since y = A/U, a fractional error in U is a fractional error in A:
`δA/A = δU/U`. A 1 % voltage calibration error is a 1 % error in h, independent of
everything above.

---

## 3. Experiment 2: K edges, Moseley's law and the Rydberg constant

| | Equation | Notes |
|---|---|---|
| **(3.1)** | `R̄_foil(λ) = (1/n) Σ Rᵢ(λ)` | n = 3 repeat scans per foil |
| **(3.2)** | `R̄_ref(λ) = (1/3) Σ Rᵢ(λ)` | only for the three 5 s references (Mo, Ag) |
| **(3.3)** | `T = R̄_foil / R_ref` | In ÷ ref1, Zr ÷ ref2, Mo and Ag ÷ mean of the 5 s references |
| **(3.4)** | `j = argmax(T_{i+1} − T_i)` | steepest single step, locates the edge |
| **(3.5)** | `T_lo = mean of 3 points before j`, `T_hi = mean of 3 points after j` | |
| **(3.6)** | `T_half = ½(T_lo + T_hi)` | |
| **(3.7)** | `λ_K = λ_k + (T_half − T_k)(λ_{k+1} − λ_k)/(T_{k+1} − T_k)` | linear interpolation to the half-height crossing |
| **(3.8)** | `E_K = hc / λ_K` | reporting only |
| **(3.9)** | `y = √(1/λ_K) = λ_K^{−1/2}` | the Moseley ordinate |
| **(3.10)** | `y = aZ + b` by OLS over the four foils | Z exact |
| **(3.11)** | `R = a²` | |
| **(3.12)** | `σ_K = − b / a` | |
| **(3.13)** | `μt = − ln T` | optional, for the attenuation discussion |

**Propagation through (3.3):**

```
δT / T = √[ (δR_foil/R_foil)² + (δR_ref/R_ref)² ]
```

**Propagation through (3.7).** Two independent routes into λ_K:

```
angular:      δλ_K = 2 d cos β · δβ ≈ 9.8 pm/deg × δβ
transmission: ∂λ_K/∂T = (λ_{k+1} − λ_k)/(T_{k+1} − T_k)   (the inverse slope of the edge)
```

The second term is why a shallow edge is harder to locate than a steep one.

**Propagation through (3.9):**

```
∂y/∂λ_K = − ½ λ_K^{−3/2}
```

| Foil | λ_K / pm | ∂y/∂λ_K / m^−1/2 per pm |
|---|---|---|
| Zr | 68.29 | 886 |
| Mo | 61.40 | 1039 |
| Ag | 48.66 | 1473 |
| In | 43.86 | 1721 |

**Propagation through (3.11) and (3.12):**

```
δR / R   = 2 δa / a
δσ_K     = √[ (δb/a)² + (b·δa/a²)² ]
```

**Direct sensitivity of R to each edge.** The Moseley fit extrapolates a narrow Z range
back to Z = σ_K, which amplifies small wavelength errors enormously:

| Perturbation | δR/R | δσ_K |
|---|---|---|
| Zr +0.1 pm | +0.46 % | +0.101 |
| Mo +0.1 pm | +0.30 % | +0.069 |
| Ag +0.1 pm | −0.42 % | −0.076 |
| **In +0.1 pm** | **−0.89 %** | **−0.171** |
| all four +0.1 pm (common) | −0.55 % | −0.076 |

**A common wavelength offset moves R by −5.5 % per pm.** Indium carries roughly twice the
leverage of any other foil, because it sits at the end of the Z range.

---

## 4. Does "statistical falls inside instrumental" hold?

Instrumental reference: half an angular step, 0.05° ≈ **0.49 pm**.

| Quantity | Observed run-to-run spread | Inside 0.49 pm? |
|---|---|---|
| Exp 2 K edges (3 runs each) | 0.02 to 0.11 pm | **yes**, comfortably |
| Exp 1(i) peak angles (3 runs) | 0.011 to 0.057° | marginal; the n = 3 reflection is at the limit |
| Exp 1(ii) λ_min (2 runs) | 0.00 to **0.75 pm** | **no** at 22, 26, 30 and 32 kV |

The assumption is safe for Experiment 2 and roughly safe for Experiment 1(i). It does
**not** hold for λ_min at four of the ten voltages, where the two repeat scans differ by
more than half an angular step. Two possible responses, both defensible:

1. Take `δλ_min` per voltage as the larger of the instrumental 0.49 pm and half the
   observed run-to-run range, and say so.
2. Keep the instrumental figure throughout and note in §4.3 that the repeat scatter
   exceeds it at four voltages, so the quoted uncertainty on h is a lower bound.

Note that with only two scans per voltage the range is a weak estimator of spread, which
is itself worth one sentence in the uncertainty section.
