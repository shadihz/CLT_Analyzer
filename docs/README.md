# CLT Laminate Analyzer - modules (developer guide)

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
Plate analyses: build the input struct as in `validation/private/ssPlateInput.m` and call `plateSolve`.

## Adding a material permanently
Imported materials can be saved in the material library window (**File > Materials...**) to the user library
(<prefdir>/CLT_Analyzer_user_materials.csv). Built-in materials are rows of `materials/materialLibrary.m` (columns: see
`materials/materialSchema.m`); after adding one run `runValidation`.

## Using the window
See [USER_GUIDE.md](USER_GUIDE.md): workflow steps, plate, studies, layup optimisation, the File menu (model files with an input
fingerprint, reports, batch runs) and the case studies.
