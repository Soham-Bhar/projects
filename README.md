# Projects

Coursework and personal projects by **Soham Bhar**, B.Sc. Physics with a second major in Data
Analytics at the National University of Singapore. I am also a part of NUS College, NUS's honours college.

Everything here is currently physics: computational simulations and laboratory work. Other
projects will be added alongside it over time. Please also see the [Not included here](#not-included-here) section.

Each project folder holds the code, the generated figures, and the written report.

> **Reuse notice.** The reports here are my own graded coursework, published as a portfolio.
> They are **not** licensed for reuse, and copying any part of them into your own submission is
> plagiarism. See [DISCLAIMER.md](DISCLAIMER.md) before using anything in this repository.

---

## Projects

| Project | What it is | Contents |
|---|---|---|
| [Driven Quadruple Pendulum](projects/quadruple-pendulum) | Chaotic dynamics of four coupled masses, integrated with a hand-coded RK4 scheme and validated against SciPy | Notebook, Typst source, 7 figures, report |
| [Quantum Bouncer](projects/quantum-bouncer) | Time evolution of a quantum particle in a gravitational potential, including quantum revivals | Python simulation, report |
| [Experimental Physics](projects/experimental-physics) | Five experiments from PC2193 and five studies from PC3193: electron spin resonance, Gaussian beam optics, the Hall effect in germanium, X-ray diffraction, magnetic moments, ion-matter interaction in SRIM, X-ray characteristics, the Paschen curve, the Zeeman effect, and magnetostriction | 10 reports, raw data, analysis workbooks, scripts, figures |
| [Asteroid Deflection](projects/collisions-thermal-ablation) | Orbital requirements for deflecting an Earth-bound asteroid, and two intervention mechanisms compared against them, propagated through the Earth-Moon system | Notebook, Typst source, 5 figures, report |
| [Diabetes Prediction](projects/data-science) | Cleaning a patient dataset, visualising it, and comparing classification methods, written in R | R script, dataset, 6 figures, report |
| [IMU Characterisation](projects/sensor-processing) | A phone inertial sensor characterised by overlapping Allan deviation, then propagated through a dead-reckoning pipeline to find which error source dominates at which timescale | 3 Python modules, raw data, figures, method note |

---

## Repository layout

```
projects/
  quadruple-pendulum/           code/ figures/ report/
  quantum-bouncer/              code/ report/
  collisions-thermal-ablation/  code/ figures/ report/
  data-science/                 code/ data/ figures/ report/
  sensor-processing/            src/ data/ figures/ report/
  experimental-physics/         reports_data_figures/<experiment>/
```

## Licensing

Two licences apply, because code and writing need different terms:

- **Code** (`.py`, `.ipynb`, scripts): [MIT](LICENSE). Use it freely, with attribution.
- **Reports, figures and written content**: [CC BY-NC-ND 4.0](LICENSE-CONTENT.md). You may share
  them with attribution, but not commercially, and not in modified form.

## Not included here

Work from my research internship and its related extension is deliberately excluded. That data, the sample identifiers,
and the unpublished results are confidential and the work of tens of others. Hence, I cannot upload them.
Additionally, I have not uploaded all scripts/figures/files etc. for all my Physics experiments as I felt that it would not be necessary to see hundreds of raw data files. Only some key files/figures and scripts are uploaded. 
