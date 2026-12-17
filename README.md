# CLT Laminate Analyzer

A MATLAB program for designing fibre-reinforced composite laminates and laminated plates, checked against the published
experiments and analyses it sets out to reproduce.

Version 3.1.0 · MIT license · MATLAB R2019b or newer, no toolbox needed

![Results > Plate: ply stress around a central hole, 2-D map and deformed 3-D view](docs/images/plate_fieldmap.png)

| __VAL__ | __GUI__ | 4 | 167 |
|:---:|:---:|:---:|:---:|
| validation rows, each with its reference | rows that drive the window | published case studies | papers and reports read |

## Checked against published results

Four studies the program was not built around were modelled in it and compared number by number. The model files stay local;
[case_studies/README.md](case_studies/README.md) lists every input and every result.

### Natural frequencies: Crawley 1979

Six graphite/epoxy cantilever plates, 30 measured modes. The program is closer to the test than the paper's own finite elements.

![Crawley 1979: computed against measured frequency](docs/images/chart_crawley.svg)

### Buckling with a hole: Nemeth 1990 (NASA TP-3007)

Fourteen compressed plates with a central hole of 42-66 % of the width. Loaded the way the test machine loads them, through a
rigid platen, the mean error falls from 27.6 % to 6.7 %. Without a hole the program reproduces the paper's own analysis
(Table 8) within 0.6 %. The remaining spread comes from the theory used, not from the solver: these loads are linear
(eigenvalue) buckling loads, which classical plate theory computes for a perfectly flat plate, while the test loads were read
off the load-deflection curves of real plates that bend from the start.

![Nemeth 1990: error of two load models against the measured buckling loads](docs/images/chart_nemeth.svg)

### Double-double laminates: Tsai's claims, as checked by Minak

Tsai's double-double laminates repeat a four-ply block [±Φ/±Ψ] instead of mirroring a quad layup. G. Minak's study tested his
claims on slides; this program repeats every check and adds the ones a homogenized calculation cannot make.

![Double-double: first-ply failure ratio under seven load cases](docs/images/chart_dd_strength.svg)

- Minak's checks reproduce to the printed digits: invariants, Trace, stacking order, homogenization, the strength ranking
  (2.074 against 2.041 for the quad and 1.798 for quasi-isotropic) and the LamSearch DD worked example. One printed value
  (slide 22) is a slip in the slides.
- The real stack is weaker than its homogenized model: the 32-ply [±27.5/±60] reaches 1.805, 13 % below 2.074, and the gap
  shrinks only as 1/n with the number of repeats. The best stack that can actually be laid up is [±22.5/±62.5] at 1.938.
- Unsymmetric DD warps after cure: about 3.5 mm on a 300 mm panel of 16 plies, 0.9 mm at 32 plies.
- With a central hole, a 24-ply DD buckles 15 % higher than a quad of the same mass.

### Rail shear test: Adams et al. 2003 (FAA)

The laminate shear moduli equal the report's own CLT values. The apparent modulus at the strain gauge is 9-13 % above the test;
independent CalculiX models (2-D, and 3-D with steel rails) agree with this program within 0.6 %, so the gap is not a solver
error.

### Every calculation has a reference

![Validation rows by kind of reference](docs/images/chart_validation.svg)

`runAll` in the folder `validation` runs everything: the validation rows, 39 literature benchmarks with tolerances, 36 smoke
checks with golden values, the __GUI__ rows that drive the window, and a check of the module layering. All pass in this release.
The plate report gives an accuracy estimate for every result and marks results outside the validated range as NOT VALIDATED.

## What it does

| Area | Functions |
|---|---|
| Laminate | ABD matrices, engineering constants, ply strains and stresses, laminate recognition, stiffness against direction, free-edge stresses and delamination onset |
| Failure | maximum stress, maximum strain, Tsai-Hill, Tsai-Wu, Hashin, Puck with in-situ strengths, a mechanism-based criterion; first-ply and ultimate failure, envelopes, nonlinear in-plane shear |
| Environment | thermal and moisture strains, residual stresses, warpage, gradients through the thickness, moisture uptake over time, hot/wet degradation |
| Plate FE | MITC4, MITC9 and MITC3+ elements on rectangles, four-sided plates, free outlines, exact hole and notch meshes; laminate zones with ply drops; rigid edges and rails; static solve with failure check, natural frequencies, buckling, large deflection with an arc-length path and branch switching, transient response, error-controlled meshes |
| Studies | parameter sweep, sensitivity, design of experiments, Monte Carlo of laminate and plate, FORM / SORM reliability, CMH-17 basis values |
| Layup design | symmetric and unsymmetric stacks, moments in the loads, double-double design maps, a genetic algorithm beyond exhaustive search, re-ranking on the plate FE model |
| Data | 37 library materials with CSV and NCAMP / CMH-17 PDF import, 32 examples, model files with an input fingerprint, reports, batch runs |

## Start

```matlab
cd CLT_Analyzer
CLT_Laminate_Analyzer
```

The window works in four steps: Material & layup, Loads & environment, Analysis, Results. The laminate updates as you type;
plates, studies and optimisation run on their own buttons. **File > Load example** opens ready models. The
[user guide](docs/USER_GUIDE.md) explains every step and menu.

| Material & layup | Analysis: plate with a hole | Results |
|---|---|---|
| ![Step 1](docs/images/step1_layup.png) | ![Step 3](docs/images/step3_plate.png) | ![Step 4](docs/images/step4_results.png) |

Optional: MATLAB Report Generator for Word / PDF reports, poppler's `pdftotext` for the PDF material import. The calculation
modules also work from scripts: see [docs/README.md](docs/README.md) and [docs/MODULES.md](docs/MODULES.md).

## Size of the work

| | |
|---|---|
| Development | since October 2026; git history from 1 November 2026, 367 commits |
| Code | 1124 MATLAB files: 13 691 lines of program, 8 112 lines of tests |
| Literature | 167 papers, reports and standards read for the checks; 46 benchmark source files quote the numbers used |
| Method | 48 written plans, each approved before building, tests written first; 149 change-log entries, each with its proof |

## Known limits

- Ultimate (last-ply) failure is less accurate than first-ply failure (WWFE comparisons in the change log).
- Buckling loads come from linear (eigenvalue) theory for a perfectly flat plate; an imperfect real plate is followed only by a large-deflection run with a given imperfection.
- Branch switching under a prescribed edge displacement is not available yet (ROADMAP X103).
- The GUI sets one displacement for all rigid-edge rows (ROADMAP X99).
- Beyond 100 000 designs the layup search is a genetic algorithm: a good design, not a proven optimum.

Everything left for later is listed in [docs/ROADMAP.md](docs/ROADMAP.md).

## Documentation

- [docs/USER_GUIDE.md](docs/USER_GUIDE.md): the window, step by step
- [case_studies/README.md](case_studies/README.md): the four case studies with every input and result
- [docs/CHANGELOG.md](docs/CHANGELOG.md): every change with its proof
- [docs/README.md](docs/README.md), [docs/MODULES.md](docs/MODULES.md): module layout and function table

## How to cite

See [CITATION.cff](CITATION.cff) (GitHub: "Cite this repository").

> Hojati Zolpirani, S. H. (2026). CLT Laminate Analyzer (version 3.1.0) [Computer software]. https://github.com/shadihz/CLT_Analyzer

## License

MIT, see [LICENSE](LICENSE). The papers used for validation are not part of the repository.
