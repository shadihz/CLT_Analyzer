# Plan W2b: rebuild the GUI on the approved workflow design (written 2026-11-29)

Part of plan WRAPUP. Design approved by the user on 2026-11-29 ("sounds like a plan … go with W2b"), with three decisions:
1. Free edge moves into the laminate analysis (Analysis > Laminate; results under Results > Laminate). It gets the edge-delamination
   onset strain there (closes ROADMAP X55).
2. Materials are not always on screen. A separate material library window (search, project / library / my library, one form per
   material with Stiffness / Strength / Thermal & moisture / Failure parameters / Statistics tabs) opens from "Materials…" and
   File > Materials. Step 1 shows the layup, the project materials as compact cards and the laminate properties.
3. Studies start from the question ("How does a result change with one input?", "Which inputs matter most?", "How likely is failure
   with scatter?", "What design value do my tests give?"). Each has three guided steps with plain-language inputs and defaults, and a
   "what you will get" panel instead of empty axes. The batch run of model files moves to the File menu.
Design canvas (private): https://claude.ai/artifact/TAmY3ABy7U8EqYmtcDMEAZ (boards 0-4, 1a library window, 3b studies).

## Evaluation of the decisions (design review, 2026-11-29)
- Free edge into the laminate analysis: agreed. The free-edge tab had 3 controls and uses only the laminate and its loads (a
  Pipes-Pagano strip), so it is a laminate result, not an analysis of its own. Comparable tools treat it as a laminate check (eLamX2
  groups laminate calculation, failure and hygrothermal modules; Laminate Tools has an Analysis / Check split).
- Material library as its own window: agreed. ESAComp keeps materials in a separate data bank; the main window then serves the
  workflow, and a beginner still sees which materials the project uses (compact cards in step 1).
- Question-first studies: agreed. Today one screen mixes sweep, Monte Carlo and basis values, with method words (DOE, FORM) as entry
  points. HyperSizer-style design studies frame the question and show the result interactively. The plain-language question is the
  entry, and the method stays visible in the description.
- Kept from the research for later (ROADMAP, not W2b): named load cases applied to laminates (HyperLaminate pattern); units switch
  at any time (ESAComp); scripting / batch API docs.

## Architecture
- CLT_Laminate_Analyzer.m stays the entry point, so users and tests keep their command. During the rebuild the new GUI lives beside
  the old one: a launcher option CLT_Laminate_Analyzer('v3'), and new code in a new module gui/ (layer above gui_helpers; pkgtool
  layering extended: gui may call every calculation module and gui_helpers; nothing calls gui except the launcher and validation).
  At the end (slice S8) the old single-function GUI is deleted and the launcher opens the new one by default.
- One model struct (the app's data, no UI handles) holds materials, layers, loads, environment, failure settings, the plate
  definition, study settings and the results. It is stored with setappdata on the figure. UI callbacks write the model and call
  pure functions that read only the model:
  - modelLaminate: R, L, M
  - modelPlateInput: P
  - modelStudy: the study options
  This replaces the nested readInputs / buildPlateInput, which read the controls directly. Save / load write and read the model
  struct through modelio (old model files keep loading: version field).
- One file per step and window: guiShell (menus, workflow column, status line, step host), guiStepLayup, guiMaterialLibrary,
  guiStepLoads, guiAnalysisLaminate, guiAnalysisPlate (with its four tabs), guiAnalysisStudies, guiAnalysisOptimise, guiResults*.
  Shared widgets (form row, folding "Advanced" block, status) go in gui/private.
- R2019b components only: uigridlayout, uipanel, uitabgroup, uibutton, uistatebutton, uidropdown, uieditfield, uitable, uiaxes,
  uimenu. Folding = a row height set to 0 / 'fit' by a link-style button.
- Every callback runs through one guard (gui/private/guarded), which puts any error on the status line. This is the W1 audit's
  structural guarantee, made central.

## Slices (each ends green: its rows, the ported runGuiTest rows, levers, runAll(true))
S1 Shell, model struct, step 1 (layup + material library window), laminate analysis and Results > Laminate (ply strains & stresses,
   failure, stiffness vs direction, environment effects). Proof: the laminate report text of the new GUI equals the old GUI's, for
   every example preset (guiLog_ texts, solve times masked).
S2 Step 2 loads & environment: per-material k3 / D3 / Mm move to the material form; advanced options folded.
S3 Analysis > Laminate options: failure criterion and mechanisms (from Failure settings), free edge with the edge-delamination onset
   (X55: interface from the free-edge stresses, one Gc).
S4 Plate: shape & mesh, supports, plate loads, solve (static / frequencies / buckling / transient, large deflection, advanced:
   shear rule, theory, finite strain, imperfection), preview with click-to-place; Results > Plate (field map, 3-D, path, animation,
   probe, report). The transient inputs are laid out properly, which removes today's invisible-fields bug. Proof: plate texts equal
   the old GUI's for every runGuiTest plate scenario.
S5 Studies, question-first: sweep (paramStudy), which inputs matter (doeStudy / rsFit), failure with scatter (monteCarlo /
   plateMonteCarlo, reliability FORM / SORM), design values (basisValues / basisPooled). Batch run under File.
S6 Layup optimisation page.
S7 File / View / Help menus: open / save (old files load), examples, export report (Word / PDF), export CSV, text size, about.
S8 Switch the entry point, delete the old GUI, finish porting runGuiTest (every G row keeps its number and meaning, controls found by
   Tag), callback coverage (every callback executed at least once by the GUI test), complexity <= 9, dryer 0 pairs, pkgtool,
   runAll(true), docs (README screenshots in W3).

## Tests first
- For each slice, the ported G rows and the new rows (workflow order, folding, defaults, library window, question-first studies)
  are written against the new GUI before its code, and fail.
- Text identity against the old GUI is the main proof that the rebuild changes no result.
- The old runGuiTest keeps testing the old GUI until S8, so both stay green during the migration.

## Estimates (my work; batch runs as before)
S1 about one session; S4 one to two sessions; S2, S3, S5, S6, S7 about half a session each; S8 one session. runAll(true) 30-40 min
at each slice end, with no other heavy MATLAB work during GUI test runs.

## Papers
None needed.

## S1 plan (written 2026-11-29, approved by the user the same day with option (a) for the dryer pairs)
Scope: shell, model struct, step 1 (layup + material cards + laminate properties), material library window, Results > Laminate.
Steps 2 and 3 show only a one-line note "built in slice S2 / S3"; loads, environment and failure settings come from the model
(example values or the defaults of today's GUI). No new physics; every number comes from the same solver calls as today.

Files (module gui = the root launcher plus the new folder gui/; checkDependencies already names it, so no layering change):
- CLT_Laminate_Analyzer.m: signature `CLT_Laminate_Analyzer(varargin)`; 'v3' calls guiShell and returns. Nothing else changes, except
  that the two pure nested helpers checkMatRanges and layerMaterials move to gui/ word for word (same names and signatures, so the
  old calls resolve to the files; old runGuiTest proves it).
- gui/guiShell.m (public): figure, File menu (Load example ▸ 32 presets, Materials…, Close), View (Text size), Help (About);
  workflow column (4 step buttons, a laminate summary box), step host, status line (Tag v3Status), Next / Run button.
- gui/modelNew.m (public): default model = today's start-up (example 1, today's control defaults for loads, environment, failure,
  nonlinear shear off). Fields: version 3, mats (cell, the material table in table units, materialSchema order), layers (cell
  material / angle / t), loads (6x1), env, fail, nlShear, matStats (table), res (R, L, M, report text, ok flag).
- gui/modelExample.m (public): model with example k applied (port of loadExample, minus the controls).
- gui/modelLaminate.m (public): [R,L,M] from the model only (port of readInputs / readEnv / readFail / diffusionProfile + cltAnalyze,
  classifyLaminate, failAll). gui/modelReport.m (public): report text (buildReport with sources and shear laws, as analyze does).
- gui/checkMatRanges.m, gui/layerMaterials.m (public, moved from the old GUI).
- gui/private/guarded.m: wraps every callback; an error goes to the status line in red, the model keeps the input and the results are marked stale (as the old GUI does with S.bad; corrected in the outcome).
  gui/private/setStatus.m: one status writer (OK green, warning orange, error red).
- gui/private/refreshLaminate.m: model -> modelLaminate -> res -> redraw of step 1 and Results > Laminate (called after every edit:
  "updates as you type", no Analyze button). A failed analysis marks the results stale (status line says so), as S.bad does today.
- gui/private/guiStepLayup.m: layup table (Tag v3Layers) with Add / Delete / Up / Down / Mirror, material cards, Materials… button,
  laminate properties (Ex, Ey, Gxy, nuxy, h, classification line), stack preview axes.
- gui/private/guiMaterialLibrary.m: window (Tag v3Library): search box, scope buttons In project / Library / My library, list,
  form generated from materialSchema in five tabs (Stiffness, Strength, Thermal & moisture, Failure parameters, Statistics =
  matStats rows of the material), buttons Add to project, New, Import (CSV, PDF)…, Remove from project (refused while a layer
  uses it), Save to my library, Done. Uses the existing importMaterialCSV / importMaterialPDF / exportMaterialCSV / materialLibrary.
- gui/private/guiResultsLaminate.m: page list Ply strains & stresses / Failure (all criteria) / Stiffness vs direction /
  Environment effects / Layup & fibre directions / Report. Drawing ports (axes and results in, no handles shared):
  lamStack, lamLayup3D, lamTopView (drawStack / draw3D / drawTop), lamStress (fillStressTab, plotThrough), lamFailure
  (fillFailTab, drawFailEnvelope, drawEnvDiff), lamEnvironment (drawHygro, drawHygro3), lamStiffness (drawStiffness).
  Shared widgets (form row, card) in gui/private as needed.
- Every function complexity <= 9, one function per file, R2019b components only.

Tests first (validation/runGuiTestV3.m, rows GV1-GV14, written before the code and seen failing; helpers local to that file,
controls found by Tag):
- GV1 v3 opens one window: File / View / Help menus, four workflow steps, status line, Next button; the old GUI does not open.
- GV2 start-up: status "Analysis OK", step 1 shows Ex / Ey / Gxy of example 1 equal to cltAnalyze of the same inputs (rel 1e-12).
- GV3 layup buttons: Add, Delete, Up, Down, Mirror give the expected layer list (exact).
- GV4 an edited angle cell re-analyses without any button (Ex label changes; no control with text 'Analyze' in the window).
- GV5 the material cards list the project materials (names and E1 / E2 / G12).
- GV6 library window: search 'carbon' filters the list, the three scopes switch it, the five form tabs exist and show the values of
  the selected material (materialSchema units).
- GV7 Add to project adds a card; Remove from project refuses a material in use (status line) and removes an unused one.
- GV8 New: schema defaults; a form edit changes the model and re-analyses.
- GV9 Import CSV (uigetfile stubbed as in runGuiTest staleChecks): material and its statistics in the Statistics tab; Save to my
  library writes the file set by appdata cltUserLibrary (temp file, deleted after).
- GV10 Results > Laminate: stress table rows = 2 x plies, failure table and envelope drawn, stiffness polar drawn, environment plots
  drawn, layup views drawn, report text not empty.
- GV11 guard: an inadmissible material (nu12^2 E2/E1 >= 1) puts the message on the status line in red, no error escapes, the
  results are marked stale.
- GV12 TEXT IDENTITY: for every example preset k = 1..32 the v3 report text equals the old GUI's report text after Load example k
  (strcmp of the joined lines, no masks needed: buildReport writes no times).
- GV13 modelLaminate is pure: called twice on the same model gives isequaln results, and equals the R that the window shows.
- GV14 Next walks steps 1 -> 2 -> 3 -> 4 and the workflow column marks the current step.
runAll(true) runs runGuiTestV3 after runGuiTest. The old runGuiTest stays green unchanged.

Levers at the end: crapReport complexity <= 9 for every new or touched function; dryer: the drawing ports duplicate the old
nested functions until S8 deletes them (see question below); pkgtool check ALL CHECKS PASSED and modules (docs/MODULES.md);
runAll(true) via devtools/runBatch.ps1 in the background (no other MATLAB work during the GUI tests). Docs: CHANGELOG, this plan's
S1 outcome, START_NEW_CHAT next step S2. Commit: Why / What / Proved, no attribution, no push.

Open question for the user: the drawing ports (about 300 lines) are structurally the same as the old GUI's nested drawing
functions, so dryer will report those pairs until S8. Options: (a) accept and list them as known pairs that S8 removes (old GUI
untouched; recommended), (b) make the old GUI call the new drawing files now (old GUI changes in code that S8 deletes anyway).
Papers: none needed.

## S1 outcome (2026-11-29)
Built as planned. `CLT_Laminate_Analyzer('v3')` opens the workflow GUI; the old GUI stays the default.
- gui/ (module gui, beside the launcher): public guiShell, modelNew, modelExample, modelAddLibrary, modelLaminate (returns R, L, M
  and the H, F it used), modelReport, checkMatRanges, layerMaterials, numList (the last three moved word for word out of the old GUI,
  whose calls now resolve to them); 62 private files: guard (guarded, guardRun, setStatus), shell (shellMenus, shellWorkflow,
  shellNote, goStep, loadExample, scaleText), step 1 (guiStepLayup, layupView, layupCell, layupOp, layupEdit, layupMove,
  materialCards), library window (guiMaterialLibrary, libFormPanel, libGroup, libScope, libRows, libList, libForm, libField,
  libRename, libAction, libNewMaterial, libRemove, matImport, matImportRead, matImportMsg, matBasisRow, matSaveMine), results
  (guiResultsLaminate, resultsPages, resultsView, lam* drawing ports), model readers (lamInputs, lamEnv, checkFail).
- Guard behaviour as built: a failing callback leaves the input in the model, the status line shows 'Warning: <message>' in red and
  the results are marked stale (appdata 'stale'), as the old GUI's S.bad. (The plan said "model stays as before"; the old-GUI
  behaviour was kept because the user must see and correct the bad input.)
- Deviations from the canvas: step 1 shows the stack preview instead of the polar stiffness plot (the polar plot is under
  Results > Laminate > Stiffness vs direction); no toolbar (Open / Save / Export come with the File menu in S7); Results > Laminate
  has a sixth page "Layup & fibre directions" (the old GUI's layup tab, so S8 loses no view).
- Tests: validation/runGuiTestV3.m, GV1-GV14, written first (RED: 'v3' not accepted). First GREEN run 12 of 14: GV11 used
  nu12 = 3, which is still admissible for T300 (9 x 10.3 / 181 < 1; now 15), and GV12 ran after GV7-GV9 had added materials to the
  v3 project (the report lists every project material); GV12 now opens fresh windows of both GUIs. Then 14 of 14: the laminate
  report text of all 32 example presets is identical to the old GUI's (strcmp, no masks).
- runAll(true) runs runGuiTestV3 after runGuiTest; the shared test helper editCell moved to validation/private.
- Levers: complexity <= 9 in every gui file (modelLaminate, layupEdit, libAction, matImport, checkFail split on the way; the old
  GUI has no function above 9); test drivers stay linear check lists as runGuiTest. dryer: 9 function pairs, all old-GUI nested
  function <-> gui port (option a: they go with the old GUI in S8; numList and editCell, which would have been pairs, are shared).
  pkgtool ALL CHECKS PASSED (791 files), docs/MODULES.md regenerated.
- Proved: runAll(true): dependency check 796 files, runValidation 843 of 843, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154,
  runGuiTestV3 14 of 14, ALL CHECKS PASSED.
- Next: S2 (step 2 loads & environment).
