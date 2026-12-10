# CLT Laminate Analyzer - modular edition

Start with `CLT_Laminate_Analyzer` (it adds all module folders to the MATLAB path itself). Needs MATLAB R2019b or newer.

## Layout
```
CLT_Laminate_Analyzer.m   entry point: opens the workflow GUI (module gui/: shell, model struct, pure model functions)
gui/         the workflow GUI (plan W2b): steps, library window, results pages      depends on: all calculation modules
case_studies/ model files of published case studies, open with File > Open model (see its README.md)
core/        laminate theory (ABD, Qbar, hygrothermal, recognition)           depends on: nothing
materials/   material library, examples, library -> struct conversion          depends on: nothing
utils/       tiny generic helpers                                              depends on: nothing
failure/     criteria, mechanisms, envelopes, delamination index inputs        depends on: core
plate/       FE solver (FSDT/MITC4), constraints, modal, buckling, recovery    depends on: failure
report/      text report                                                       depends on: failure, utils
modelio/     save / load of whole models (inputs, note, fingerprint, results)   depends on: utils
gui_helpers/ view-only helpers (colour limits, tooltips, guide text)           depends on: nothing
validation/  benchmarks, comparison with experiments, dependency checker
docs/        this file, MODULES.md (function table)
```
`private/` sub-folders hold helpers that only their own module may use.

## Working rules (so that changing one part does not break another)
1. Change the physics only inside its module; the GUI just calls the public functions.
2. Keep public signatures stable. If one must change, search for the function name (see `docs/MODULES.md`).
3. After every edit run `runValidation` (numerical benchmarks) and `checkDependencies` (layering rules).
4. A new calculation goes into a module as its own file with a header comment; never inside the GUI file.
5. Add a benchmark row to `runValidation` for every new calculation (analytical, published or measured value).

## Using the modules without the GUI
```matlab
M = libraryMaterial('T300/5208 carbon/epoxy');
L = makeLaminate(M,M.name{1},[0 45 -45 90 90 -45 45 0],0.125);
R = cltAnalyze(M,L,[300;0;0;0;0;0],0,defaultEnv());   % A,B,D, Ex.., ply stresses
Fa = failAll(R,defaultFail(4));                         % failure indices and strength ratios
```
Plate analyses: build the input struct as in `ssPlateInput` inside `validation/runValidation.m` and call `plateSolve`.

## Adding a material permanently
Append a row to `materials/materialLibrary.m` (22 columns, see the header comment of that file) and run `runValidation` (check D1).

## Saving and loading models
Toolbar: **Save model...** stores every input of the window (materials, layers, loads, environment, failure settings, plate, constraints) in a .mat file together with a free-text note, the MATLAB release and a SHA-256 fingerprint of the inputs. **Load model...** restores it, re-runs the analysis (and the plate solution if one was saved) and reports the maximum deviation from the saved results. Identical fingerprints = identical inputs, so a validated run can always be identified and reproduced. Use the note to record the specimen / data source and quote the fingerprint in `validation/VALIDATION_LOG.md`.

## Non-rectangular plates (cutouts)
The plate tab has a cutout table (rectangles and circles) with presets (L-shape, central opening, central circular hole, edge notch). Elements whose centre lies inside a cutout are removed; the removed region is drawn in grey and shows no results. The new free edges are not constrained automatically: add constraints on them in the constraint table. Circular edges are staircases of elements, so refine the mesh near holes and do not read stress concentrations at hole edges quantitatively. Orthogonal shapes (L, U, T, windows, notches) aligned with the mesh are exact. Not available: skewed or curved outer boundaries, in-plane rotation (bz) as a degree of freedom (it has no effect on the 4-node membrane elements used).
