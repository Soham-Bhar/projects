# Asteroid Deflection in the Earth-Moon System

Orbital requirements for deflecting an Earth-bound asteroid, and two intervention mechanisms
compared against them. Submitted for **PC3246 Astrophysics I**.

**[Read the report (PDF)](report/asteroid-deflection.pdf)**

![Minimum deflection velocity](figures/A1_dvmin.png)

## The problem

An asteroid impact is one of the few natural hazards that can be prevented outright, given
enough warning. A small velocity change applied early grows into a large along-track
displacement by the time of the predicted encounter, so the required change scales roughly as
the inverse of the warning time.

Two features complicate the geometry. Earth's gravity bends an approaching trajectory inward,
so a body need not be aimed at the geometric disc to strike: the relevant target is the capture
radius, which exceeds Earth's radius by a factor set by the ratio of escape speed to approach
speed. The Moon then perturbs the encounter further.

## Method

1. **Capture geometry.** The deflection requirement is set against the capture radius rather
   than Earth's physical radius, with the gravitational focusing factor carried explicitly.
2. **Minimum velocity change.** The required impulse is derived as a function of warning time
   and approach speed, giving the envelope the intervention has to clear.
3. **Thermal ablation.** A slab model for laser or solar ablation, with the recoil impulse
   following from the mass loss rate.
4. **Earth-Moon encounter.** The deflected trajectory is propagated through the Earth-Moon
   system rather than treating Earth in isolation.
5. **Phase sensitivity.** The outcome is mapped against the phase of the encounter, which sets
   how much of the deflection is usefully converted into miss distance.

## Figures

| Figure | Shows |
|---|---|
| [`A1_dvmin.png`](figures/A1_dvmin.png) | Minimum velocity change against warning time |
| [`A2_ablation.png`](figures/A2_ablation.png) | Thermal ablation model and the recoil it produces |
| [`A3_requirements.png`](figures/A3_requirements.png) | Intervention requirements against the deflection envelope |
| [`A4_encounter.png`](figures/A4_encounter.png) | Trajectory through the Earth-Moon system |
| [`A5_phase.png`](figures/A5_phase.png) | Sensitivity of the outcome to encounter phase |

## Contents

```
code/asteroid_deflection.ipynb   model, propagation and figure generation
code/report.typ                  Typst source of the report
figures/                         generated plots
report/asteroid-deflection.pdf   compiled report
```

## A note on authorship

This report is joint work with **Christopher Julian Lee Yung**. The modelling and the written
report were produced together.

## Running it

```bash
pip install numpy scipy matplotlib
jupyter lab code/asteroid_deflection.ipynb
```

---
Code: MIT. Report and figures: CC BY-NC-ND 4.0. See [DISCLAIMER.md](../../DISCLAIMER.md).
