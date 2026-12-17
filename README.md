# CLT Laminate Analyzer

A MATLAB tool for the design of fibre-reinforced composite laminates: classical laminate theory (CLT), ply failure, hygrothermal
effects, and a finite-element solver for laminated plates (statics, natural frequencies, buckling, large deflection, transient
response). Every calculation is checked against closed-form solutions, 3-D elasticity and published tables and tests.

Version 3.0.1. MIT license.

![Step 1 Material & layup](docs/images/step1_layup.png)

## What it does
- Laminate: ABD matrices, engineering constants, ply strains and stresses, laminate recognition (symmetric, balanced,
  quasi-isotropic, ...), stiffness against direction, free-edge stresses.
- Failure: maximum stress, maximum strain, Tsai-Hill, Tsai-Wu, Hashin, Puck (with in-situ strengths) and a mechanism-based
  criterion; failure indices, strength ratios, first-ply and ultimate failure, failure envelopes; nonlinear in-plane shear.
- Environment: temperature and moisture (residual stresses, warpage, through-thickness gradients, moisture uptake, property
  degradation).
- Plate FE (first-order shear deformation, MITC4 / MITC9 / MITC3+ elements): rectangular plates, four-sided plates, free
  outlines on triangle meshes, holes and V-notches with exact meshes, cutouts; clamped / simply supported / free / elastic /
  point supports, rigid edges and rails; pressure, point, patch and line loads. Static solve with failure check, natural
  frequencies, buckling load factors, large deflection (with an arc-length path past load maxima), transient response, convergence study and error-controlled meshes.
- Studies: parameter sweep, sensitivity, design of experiments, Monte Carlo (laminate and plate), reliability (FORM / SORM),
  basis values from test data (CMH-17, single and pooled batches).
- Layup optimisation: maximum buckling load, maximum first-ply failure load, the smaller of both, stiffest layup, fewest plies.
- Material library with import (CSV, NCAMP / CMH-17 PDF tables) and export; model files with a fingerprint of the inputs so that
  a saved result can be reproduced; reports; batch runs of model files.

## Requirements
MATLAB R2019b or newer (developed and tested on R2025b). No toolbox is needed. Optional: MATLAB Report Generator for Word / PDF
reports (without it the report is written as text); poppler's `pdftotext` for the PDF material import.

## Start
```matlab
cd CLT_Analyzer
CLT_Laminate_Analyzer
```
The window has four workflow steps on the left: 1 Material & layup, 2 Loads & environment, 3 Analysis, 4 Results. The
laminate is analysed while you type; the plate is solved with its Solve buttons. **File > Load example** gives ready models.
The [user guide](docs/USER_GUIDE.md) explains every step and menu.

| 3 Analysis: plate with a central hole | 4 Results: field map of the plate |
|---|---|
| ![Plate setup](docs/images/step3_plate.png) | ![Field map](docs/images/plate_fieldmap.png) |

![Step 4 Results](docs/images/step4_results.png)

The calculation modules can also be used without the window: see [docs/README.md](docs/README.md) and
[docs/MODULES.md](docs/MODULES.md).

## Validation
`runAll` (folder validation/) runs every check; all pass in this release:
- `runValidation`: 897 rows against closed-form solutions (Navier, Levy, Timoshenko), 3-D elasticity (Pagano), published tables
  (Leissa, Reddy, Nemeth, Zienkiewicz-Zhu, WWFE, ...) and measured data; validation/traceability.csv names the source of each
  row.
- `runSmokeTest`: 36 golden-value checks; `runBenchmarks`: 39 literature benchmarks with tolerances (validation/benchmarks).
- `runGuiTest`: 166 rows that drive the window; a dependency check of the module layering.

The plate report states an accuracy estimate for every result and marks results outside the validated range as NOT VALIDATED
or NOT VALID (for example a linear solve with deflections larger than about the thickness).

Known limits (details in [docs/ROADMAP.md](docs/ROADMAP.md)):
- Adams 2003 V-notched rail shear: the apparent gauge modulus is 9-13 % above the test and 6-8 % above the paper's own FE; independent CalculiX models (2-D and 3-D with steel rails) agree with the tool within 0.6 % (ROADMAP X98, rows EF1, EF2, EF5).
- The arc-length path passes load maxima but does not switch branches at bifurcation points (X91).
- Ultimate laminate failure and the Puck results for external-pressure tubes are less accurate than first-ply failure (WWFE
  comparisons in the CHANGELOG).
- Nonlinear in-plane shear cannot be combined with a rigid edge (X99).

## Case studies
[case_studies/README.md](case_studies/README.md) compares the tool with three papers chosen as independent tests:
Crawley 1979 (30 measured natural frequencies, mean error 7.3 %), Nemeth 1990 (buckling of plates with holes: the paper's own
analysis within 0.6 %, tests 4.9 % mean error without a hole) and Adams et al. 2003 (rail shear test). The model files
themselves stay local.

## Documentation
- [docs/USER_GUIDE.md](docs/USER_GUIDE.md): how to use the window.
- [docs/CHANGELOG.md](docs/CHANGELOG.md): every change with its proof; [docs/ROADMAP.md](docs/ROADMAP.md): future possibilities.
- [docs/README.md](docs/README.md) and [docs/MODULES.md](docs/MODULES.md): module layout and function table.

## How to cite
See [CITATION.cff](CITATION.cff) (GitHub shows "Cite this repository"):

> Hojati Zolpirani, S. H. (2026). CLT Laminate Analyzer (version 3.0.1) [Computer software]. https://github.com/shadihz/CLT_Analyzer

## License
MIT, see [LICENSE](LICENSE). The papers used for validation are not part of the repository.
