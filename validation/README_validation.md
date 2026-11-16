# Validation guide

## 1. Automatic benchmarks - `runValidation`
Checks the modules against closed-form solutions: quasi-isotropy, off-axis modulus, thermal expansion, isotropic plate stiffness, failure indices reproducing the ply strengths for six criteria, plate deflection / natural frequency / buckling load of a simply supported plate, clamped plate, point load, bending stress recovery, interlaminar shear (beam theory), a line support placed BETWEEN mesh nodes, hygrothermal residual stress of a two-material laminate, library sanity. All must pass after every change.

Traceability (roadmap X69): the results table has two more columns, read from `validation/traceability.csv` by the row's first word (rows of one loop share an id):
- `Evidence`: what the row compares against. *closed form* (an exact formula or series: Navier, Timoshenko coefficients, patch tests, Pagano's 3-D solution), *published analytic* (a computed value printed in a paper: tables, figures, eigenequations of a paper solved here), *experiment* (data measured in a test; a published computed value is not an experiment), *internal consistency* (equilibrium, two code paths, invariance, input checks, limits of the own formulas, transcription checks) and *regression* (a value recorded from an earlier run of this code).
- `Restated`: 1 when the row was changed after its first run (tolerance, mesh, reference or comparison); where it is disclosed is in the file's `note` column.
A new row needs a line in the CSV: group DC (always run last) fails on a row without an entry, on duplicate ids and, in a full run, on entries without a row. `runAll` prints the count per evidence type.

## 1b. Smoke test and golden results - `runSmokeTest`
Headless pass over every example of `exampleLibrary` (laminate theory, 6 failure criteria, classification, report, failure envelope) and over three representative plates (static + recovery, modal, buckling). It catches crashes and non-finite results, and compares ~120 key numbers with `validation/golden/golden_smoke.csv` (relative tolerance 1e-6) so that no result changes silently.
- First time: run `runValidation` (must be fully green), then `runSmokeTest('record')` once to create the golden file, then `runSmokeTest` should print ALL PASS.
- After an INTENDED physics change (for example transverse shear inputs, item A1): check with `runValidation`, look at which golden values moved, then re-record.
- The golden values are a regression reference, not proof of correctness; only `runValidation` rows and cited data validate.

## 2. Comparison with experimental or published data - `compareWithExperiment`
1. Put the data in a CSV: columns `x, y [, standard deviation]` (e.g. fibre angle and modulus).
2. Write a model function that returns the prediction for one x (see `example_offaxis_modulus.m`).
3. Run `compareWithExperiment('file.csv',@model)`: RMSE, MAPE, R^2, bias, plot.
4. Record the result in `VALIDATION_LOG.md` (below) with the source of the data and the material data used.

## 3. Suggested data sets
- ASTM D3039 tension (E1, nu12, Xt), D3410/D6641 compression (Xc), D3518 +-45 shear (G12, S), D7078 shear.
- Off-axis tension tests (Ex versus angle) - checks the transformation and the material data.
- Published failure envelopes of the World-Wide Failure Exercise (WWFE) for criteria comparison.
- Hole-free plate tests under pressure or point load (deflection), modal tests (frequencies).
- Material data must be YOUR measured values: the library values are typical numbers only.

## 4. Known approximations to keep in mind when comparing
Transverse shear G13 = G12 and G23 = E2/2.8; Hashin's transverse shear strength S23 = Yc/(2 tan 53 deg) (not an input); the plate model is a first-order shear theory; peel stress and the fracture-based delamination values are onset ESTIMATES; hot/wet degradation is the Chamis model; failure is first-ply failure, no progressive damage.

## VALIDATION_LOG.md template
| date | case | source / specimen | quantity | measured | model | error % | material data used | status |
|---|---|---|---|---|---|---|---|---|
