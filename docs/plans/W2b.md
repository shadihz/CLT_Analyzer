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

## S2 plan (written 2026-11-29, approved by the user the same day)
Scope: step 2 Loads & environment per design board 2; the per-material k3 / D3 / Mm lists of today's tab become fields of the
material form; advanced environment options folded. Failure settings, in-situ and nonlinear shear stay for S3. No new physics.

Model: m.loads and m.env as in S1, minus the three text lists env.k3 / env.D3 / env.Mm. New m.matHyg: table name / k3 [W/mK] /
D3 [mm^2/s] / Mm [% mass], 0 = not given (the materialSchema convention), keyed by material name (rename and remove keep it in
step; a material without a row has 0s). materialSchema, the library rows and the CSV format do not change (these three values were
never library data). lamEnv builds the lists the solver takes from matHyg: all project materials given -> one value each (as the
old comma lists); none given -> [] (equal conductivities; published moisture data); some given -> refused with the missing
material names on the status line (today: "give one per material").

Files:
- gui/private/guiStepLoads.m (replaces the S1 note on page 2): panel "Laminate loads" (Nx Ny Nxy, Mx My Mxy; Tags v3Load1-6),
  panel "Environment" (check box v3EnvOn; T, cure T, moisture: v3EnvT, v3EnvTsf, v3EnvM), link-style button v3EnvAdvanced
  "Advanced: gradient, moisture uptake, property degradation" that folds a block (row height 0 / 'fit'; folded at start) with
  v3EnvDTz, v3EnvMoist (uniform / diffusion), v3EnvRH, v3EnvDays, v3EnvFaces, v3EnvDeg; an info line v3EnvInfo (the old GUI's
  updateEnvInfo text: dT, moisture, lowest retention) and the note that k3 / D3 / Mm are in the material form.
- gui/private/loadsView.m: fields from the model (after Load example, the fields show the preset); loadsEdit.m: a field into
  m.loads / m.env, then refreshLaminate. envInfoText.m: the info line from R.H (port of updateEnvInfo).
- Material form, tab Thermal & moisture: three more fields libH_k3, libH_D3, libH_Mm (project materials only) -> m.matHyg.
- lamEnv: lists from m.matHyg (lamHygList.m, one small function).
- refreshLaminate calls loadsView as it calls layupView.

Tests first (runGuiTestV3, rows GV15-GV22, written before the code and seen failing):
- GV15 step 2 shows the six loads of the loaded example; editing Nx re-analyses (report line "Nx" changes, m.loads(1) set).
- GV16 environment on, T / cure T / moisture write m.env and re-analyse; the report shows the environment block.
- GV17 the advanced block is folded at start, the link unfolds and folds it, the six advanced controls live in it.
- GV18 the info line equals the old GUI's envInfo text for the same inputs (environment on, degradation on).
- GV19 k3 / D3 / Mm in the material form write m.matHyg; giving them for only some materials is refused on the status line (red,
  names the missing material) and the results are marked stale.
- GV20 rename and remove of a material keep m.matHyg in step.
- GV21 TEXT IDENTITY for the environment scenarios of today's GUI tests, old GUI (comma lists) against new GUI (form values):
  (a) environment on, T 80, M 1 with degradation; (b) top-minus-bottom 40 K with k3 per material (G50); (c) moisture by diffusion,
  D3 1e-6 / 1e-6, Mm 1.2 / 1.5, 30 days (G52). Report texts strcmp, and the info lines too.
- GV22 Next from step 1 lands on step 2 with its controls visible (the S1 note is gone).
GV12 (32 presets) stays and still passes. Old runGuiTest unchanged.

Levers: complexity <= 9, dryer: no new pairs except old GUI <-> port (option a), pkgtool, runAll(true) via runBatch in the
background; docs (CHANGELOG, S2 outcome, START_NEW_CHAT next step S3); commit Why / What / Proved, no push.
Papers: none needed.

## S2 outcome (2026-12-02)
Built as planned. Step 2 of the v3 GUI holds the laminate loads, the environment with a folded Advanced block and the info line;
the per-material k3 / D3 / Mm are fields of the material form (tab Thermal & moisture) and live in m.matHyg (name / k3 / D3 / Mm,
0 = not given). lamEnv builds the solver lists with lamHygList: all materials given -> one value each, none -> [], some -> refused
only where the solver uses the value (k3 with a gradient, D3 / Mm with diffusion; as the old GUI's count check).
- New gui/private files: guiStepLoads, envAdvancedBlock, envRow, envBox, envAdvanced, loadsFields, loadsEdit, loadsView,
  envInfoText, lamHygList, libHygFields, libHyg; changed: modelNew (matHyg; env without the text lists), lamEnv, refreshLaminate,
  libForm / libFormPanel / libRename / libRemove (matHyg kept in step), guiShell (page 2), libList (see below).
- Two solver bugs found by the GV21 identity test and fixed at the root (they also affected the old GUI, whose tests never set k3):
  1. cltAnalyze took the ply resistances as t ./ k3(L.mat) with k3 as typed: a row k3 (the old GUI's comma list) gave an n x n
     matrix, so n^2 "interfaces" and wrong thermal loads. Now columns, in the new core/private/gradientTemps (row AU7).
  2. progressiveFailure, puckDamage and cltSecant re-index the materials one row per ply but passed k3 per material, so any
     analysis with a gradient and k3 failed while building the report. New core/plyEnv maps H.k3 to the plies (rows AU5, AU6).
- A latent S1 bug: libList took max(1, find(...)), which is empty when the selected material was removed, so Remove ended in a
  status-line error after the model had changed. Fixed (GV20 found it).
- Tests: GV15-GV22 written first (RED: no step 2 controls). Test fixes on the way: GV19 must give k3 to every project material
  (GV9 had imported one more), GV20 selects the material before renaming it, GV21 sets the moisture dropdowns through their
  callbacks. Final: runGuiTestV3 22 of 22, incl. GV21 report text and info line identical to the old GUI in the three environment
  scenarios (hot/wet with degradation; 40 K gradient with k3 0.7 / 0.4; diffusion with D3 1e-6 / 1e-6, Mm 1.2 / 1.5, 30 days).
- Levers: complexity <= 9 in gui/ and the new core / failure files; puckDamage (touched) 11 -> 9 by failure/private/pkOptions;
  cltAnalyze (touched) 18 -> 15 by gradientTemps, the rest is ROADMAP X93. dryer: the same 9 old GUI <-> port pairs, no new
  pair. pkgtool ALL CHECKS PASSED, docs/MODULES.md regenerated.
- Proved: RED on AU5, AU6 (k3 refused on the per-ply paths), AU7 (65 interface temperatures instead of 3); runAll(true): dependency
  check 811 files, runValidation 846 of 846, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154, runGuiTestV3 22 of 22.
- runGuiTestV3 now takes about 18 min (two text-identity passes through the old GUI); runAll(true) about 32 min.
- Next: S3 (Analysis > Laminate options: failure criterion and mechanisms, in-situ, nonlinear shear, free edge with X55).

## S3 plan (written 2026-12-02, approved by the user the same day)
Scope: page 3 Analysis > Laminate options (replaces the S1 note): failure criterion, F12*, in-situ, failure mechanisms (folded),
nonlinear shear, free-edge strip width; Results > Laminate gets a seventh page "Free edge" with the edge-delamination onset (X55).
"Fit shear law..." moves to the material library window (it writes K, n of a material; decision 2). No new physics except X55.

X55 rule (one decision, one pure function): core/freeEdgeDelam(M,L,F,Ft) -> interface k = largest mechanical averaged sz
(F.szAvg - Ft.szAvg) among interfaces between UNLIKE plies (other angle or material; a 90/90 split releases no energy), plus its
mirror n - k for a symmetric laminate; Gc = min GIc of the two plies' materials (M.GIc, N/mm); O = edgeDelamOnset(M,L,ifc,Gc);
returns ifc, Gc, epsC, sigC and the factor on the applied Nx (epsC / eps_x, Nx > 0). No tensile sz or GIc not given -> no onset,
with the reason. Checked by hand today: the rule picks O'Brien's own interfaces for [+-30/+-30/90/90bar]s ([4 7]) and
[45n/-45n/0n/90n]s, n = 1, 2 ([3 5], [6 10]; the 90/90 midplane has the largest sz in n = 2 and is excluded by the rule).
Not included (stays ROADMAP X55): curing-stress energy in G, mode-dependent Gc.

Model: m.fail, m.nlShear, m.env.insitu as in S1 / S2; new m.fe = struct('b',10) (strip half width / laminate thickness).
m.res.fe = free-edge result of the current analysis, cleared by every refresh.

Files:
- core/freeEdgeDelam.m (public, pure, above).
- gui/private/guiStepAnalysis.m: page 3 panel "Laminate options": v3Crit (critNames), v3F12, v3InSitu, v3NlShear, v3FeB; link
  v3MechAdvanced folds the mechanisms block (7 check boxes v3MechOn1-7, 7 dropdowns v3MechCrit1-7, phi0 / d / IFSS / Vf / l_e /
  geometric l_e / process zone / BK exponent); failEdit.m (a control into m.fail / m.nlShear / m.env.insitu / m.fe, then
  refreshLaminate); failView.m (controls from the model, after Load example). Plate / Studies / Optimise keep a one-line note (S4-S6).
- Results > Laminate page 7 "Free edge": interface dropdown v3FeIf (default = the X55 interface), axes v3FeAx (sz, txz, tyz over
  two thicknesses), text v3FeTxt = the old GUI's freeEdgeText lines (port, lamFreeEdgeText.m) + an "EDGE DELAMINATION ONSET
  (O'Brien 1982)" block from freeEdgeDelam. Computed when the page is opened (0.75 s for 8 plies, more for thick laminates, so not on
  every keystroke), cached in m.res.fe; an edit while the page is open recomputes.
- Report page: the laminate report (modelReport, unchanged, so GV12 stays) followed by the free-edge block once computed.
- Material library, tab Failure parameters: button "Fit shear law..." on the selected material (inputdlg with strain unit and data;
  the old row-number field is not needed); writes K12 / n12 into m.mats, status line as today.

Tests first:
validation rows (v_AW, solver level): AW21 O'Brien +-30 laminate: chosen interfaces [4 7] and epsC equal to AW11's edgeDelamOnset;
AW22 [45n/-45n/0n/90n]s n = 1, 2, 3: chosen [3 5]n (O'Brien's 0/90 interfaces); AW23 Kim and Soni's five laminates: chosen
interfaces against the hand-picked ifKS of AW15 (not run yet; a mismatch goes to the user before any change); AW24 a 90/90
interface is never chosen, compressive sz or GIc = 0 give no onset with the reason; AW25 hybrid laminate: Gc = min GIc of the two
materials.
runGuiTestV3 (GV23-GV31): GV23 page 3 shows the options (no S3 note) and each of the 7 criteria gives the old GUI's report text
(strcmp); GV24 mechanisms block folded at start, unfolds; a mechanism scenario (criterion mechanism-based, two mechanisms off,
kinking, phi0 3) gives the old GUI's report; GV25 F12* = 1.2 or Vf = 1.5: status red, results stale, no error escapes; GV26 in-situ
on: report equals the old GUI's (In-situ strengths block); GV27 nonlinear shear with K, n: report equals the old GUI's (+-45 block);
GV28 Fit shear law in the library window: stubbed curve gives K = 120, n = 6 (as G83); GV29 Free edge page: three stress curves, text
lines equal the old GUI's freeEdgeText for the same interface and strip width; GV30 the onset block equals freeEdgeDelam called
directly (rel 1e-12), default interface = the chosen one, a material without GIc says "Gc not given"; GV31 strip width writes m.fe.b
and an edit with the page open recomputes. GV12 (32 presets) and the old runGuiTest unchanged.

Levers: complexity <= 9 (new and touched), dryer no new pairs except old GUI <-> port (freeEdgeText, mechanism block; option a,
removed in S8), mutation on freeEdgeDelam with a scratch script of AW21-AW25, pkgtool check + modules, runAll(true) via runBatch.
Docs: CHANGELOG, S3 outcome, ROADMAP X55 narrowed to the curing-energy / mode-mix remainder, START_NEW_CHAT next step S4; commit
Why / What / Proved, no push.
Papers: none needed (O'Brien 1982 and Kim and Soni 1984 are in sources/). Optional, for the X55 remainder later: T.K. O'Brien,
"Mixed-mode strain-energy-release rate effects on edge delamination of composites", ASTM STP 836 (1984).

## S3 outcome (2026-12-02)
Built as planned, with these differences:
- Rule refinement found by the RED run of AW24: compressive (or zero) Nx turned an outer interface tensile and still gave an onset;
  O'Brien's model is derived for tension, so freeEdgeDelam refuses Nx <= 0 with the reason (before choosing an interface).
- GV30 does not test "GIc not given" in the GUI: a material without GIc in a layer already blocks the analysis (old GUI row G81),
  so that case is tested at solver level only (AW24).
- Dryer found failFields <-> loadsFields (1.00): instead of a new pair, one table gui/private/guiFields with one modelEdit / modelView
  for steps 2 and 3 (loadsFields, loadsEdit, loadsView removed); foldBlock replaces envAdvanced (both folding links).
- shearPoints moved out of the old GUI into gui/shearPoints (signature unit, data), so the old and new Fit shear law share it.
- Mutation (scratch mirror of AW21-AW26): first 12 of 18; the survivors showed untested paths, now rows AW24 (zero Nx, all plies
  alike) and AW26 (curing stresses: the choice and the factor use only the mechanical part; Kim and Soni's n = 1 laminates with their
  -200 F cure keep their interfaces). Final 16 of 18; the two left are equivalent on every tested laminate (sz - Ft -> sz + Ft: no
  tested cure reorders the interfaces; smax > 0 -> >= 0: differs only for an exactly zero largest sz).
- Tests: AW21-AW26 (group AW 30 of 30), GV23-GV31 (RED: no v3Crit / v3F12 / seventh page). Test fixes on the way: the old GUI has
  two dropdowns with ItemsData 1:7 (the criterion is found next to its F12* label), the old interface list has no callback.
- Proved: runAll(true): dependency check 823 files, runValidation 852 of 852, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of
  154, runGuiTestV3 31 of 31.
- Next: S4 (plate).

## S4 plan (written 2026-12-02, approved by the user the same day: split into S4a / S4b / S4c)
Size: the old plate tab has 66 controls, about 1500 lines of nested functions (inputs, solvers, text, 2-D / 3-D views, animation,
clicks) and about 100 of the 154 runGuiTest rows. One slice would not end green in one session, so S4 is split; each part ends green
(its rows, levers, runAll(true)) and is committed on its own.

Data shape first: m.plate = the old model file's plate part, word for word (in.plate fields a, b, nx, ny, p, notched, contact,
eqShear, hygro, stab, gx, gy, gr, map, quad, tri, outline, mesh, target, theory, order; tables constraints / pointLoads / distLoads /
cutouts in the old 12 / 7 / 10 / 6-column cell layouts; trans; plus the large-deflection, eigen and shear-rule settings that the old
file keeps in controls only). Why: the readers port word for word, S7 loads old model files by copying, and a test scenario is one
old model file given to both GUIs.

S4a  Plate inputs, solve, report text
- Page 3 gets an analysis list on the left: Laminate options (S3) / Plate / Studies (S5) / Optimise (S6).
- Plate in four tabs (design board 3): Shape & mesh (rectangle / four-sided / free outline, mesh mode, grading, exact hole mesh,
  element order, cutouts and notches table), Supports (presets, constraint table, Add edge / Add point / Duplicate / Delete),
  Loads (pressure, point loads, patch and edge line loads), Solve (Static, Natural frequencies, Buckling, Transient with its five
  inputs laid out in one visible row: fixes the W2a layout bug; Convergence study; folded Advanced: transverse-shear rule, plate theory,
  large deflection with steps, imperfection, finite strain, stabilisation, notched-strength and contact inputs). A preview axes beside
  the tabs (port of ppPreview: outline, cutouts, constraints, loads), no clicks yet.
- Pure functions (gui/): modelPlateInput(m) -> P (port of buildPlateInput, readGeometry / readSupports / readLoads / readAnalysis,
  gridMeshAdvice, generalMeshSetup; no S.adapt cache: the error-target mesh is rebuilt on each solve, deterministic, so the text
  is the same), modelPlateSolve(m,kind) -> pr (Res, Rec, linearity, first-ply load, linear comparison; port of solvePlate /
  runModal / runBuckling / runTransient / runConvergence), modelPlateText(m,pr) -> lines (port of showPlateText and the pt*
  functions, showEigenText, convText). One status line (the old second plate status merges into it).
- Results > Plate: page list Report / Eigen modes table / Transient w(t) / Convergence table (the maps come in S4b).
- Tests first (runGuiTestV3 GV32-GV45): page and tabs exist and write m.plate; transient inputs visible (the W2a bug);
  TEXT IDENTITY of the plate text against the old GUI for about 15 scenarios, each one old model file loaded into both GUIs:
  plain plate, V-notch exact mesh, hole exact mesh, sandwich, four-sided plate, free outline (MITC3), Auto scenario, Auto error
  target, natural frequencies, buckling, transient, large deflection with imperfection and finite strain, option 7, RZT, convergence;
  the five refusals of W1 (G149-G153) on the status line in red; modelPlateInput pure (twice isequaln).
- Estimate: one session.

S4b  Results > Plate viewer (user, 2026-12-02: ask for the graphical bug the user found before planning S4b in detail)
- 2-D field map with the field list and click tools off, 3-D view (field height map, real thickness with ply / field colouring,
  section cut, true deformed, view presets), path plot, node / element query, worst-element list, eigen mode view, animation (Play,
  Stop, Export GIF / MP4). Ports of the drawing functions (pp*, drawSolid, drawTrueDeformed, heightMapZ, playAnim ...).
- Tests: ports of G23-G36, G109, G112, G138, G139 (drawn objects, frame counts, GIF size) plus query text identity.
- Estimate: one session.

S4c  Click-to-place and the rest
- Clicks on the preview: place / delete point constraints and point loads, outline vertices (add, move by drag, New outline),
  snapping to mesh nodes; presets that depend on the mesh. Tests: ports of G90, G114, G121, G122, G133-G135.
- Estimate: half a session.

Levers as before (complexity <= 9, dryer: only old GUI <-> port pairs, which S8 removes; pkgtool; runAll(true)); docs and one
commit per part. The old GUI and runGuiTest stay unchanged (S8 ports the rest of the G rows).
Papers: none needed (no new physics; every number comes from the same solver calls).

## S4a outcome (2026-12-02)
Built as planned, with these points:
- Model: m.plate = the old model file's plate part word for word (plateDefault: the old start-up plate) plus nlin and nmodes,
  which old files do not keep; m.res.plate = the last plate analysis, m.res.plateCv = the last convergence study. A plate result
  is kept after a laminate change while its stiffness signature is unchanged (stresses, failure and first-ply load recomputed:
  port of plateAfterAnalysis, gui/private/plateKeep). gui/modelImportOld reads the plate part of an old model file (S7 extends it).
- Pure functions (gui/): modelPlateInput, modelPlateSolve ('static', 'transient', 'modal', 'buckle', 'convergence'),
  modelPlateText; about 60 small private files (readers, mesh setup, pt* text blocks, status, preview, tabs). The input controls of
  steps 2 and 3 share one table (guiFields, now with '#k' vector elements, modelField) and one modelEdit / modelView.
- Page 3 has the analysis list (Laminate options / Plate / Studies / Layup optimisation); Analysis > Plate has the four tabs and
  the preview; the transient inputs sit in one visible row (W2a bug fixed); Results > Laminate / Plate has four plate pages
  (report, mode table, transient w(t), convergence table; no extra convergence window). A solve switches to its result page.
- Deviations: the worst-element list uses the old default shown field (failure index) until S4b adds the field list; the
  error-target mesh is rebuilt at every solve (the old GUI cached it); a convergence-study error keeps the old wording
  ('Convergence study: ...'); G152 (large-deflection transient on inclined edges) is not among the identity scenarios.
- Name clash found by pkgtool: plate/private/plateLoads exists, so the reader is gui/private/plateInLoads.
- Tests: GV32-GV45 written first (RED: no analysis list, no plate solve button). The identity harness (one old model file per
  scenario, loaded into both windows) first passed vacuously in six scenarios (both GUIs refused identically: scenario inputs
  leaked from one scenario to the next, rectangle supports on the free outline, too large a load for large deflection); a strict
  outcome check (each scenario must solve, each refusal scenario must refuse) found them, and the harness now starts every
  scenario from a base with the pristine plate part. Final: GV32-GV45 14 of 14, plate text and status identical to the old GUI
  in 19 scenarios, 15 that solve and 4 refusals (solve times masked).
- Levers: complexity <= 9 (plateMeshText, plateSync, plateElemField, plPrevCons split); dryer 23 pairs, all old GUI <-> port
  (removed in S8); pkgtool ALL CHECKS PASSED, MODULES regenerated.
- Next: S4b (ask the user for the graphical bug first), then S4c.

## S4b plan (written 2026-12-02 after the user's bug report; waiting for the user)
User's report: "the real thickness view shows deformation only on the top layer, the lower ones and the first one on the bottom
are flat; there might be other bugs in the view in the plate solver".
Diagnosis (old GUI, default plate, real-thickness view): the geometry is right. At the plate centre every ply face, bottom of ply 1 to
top of ply 16, is displaced by exactly scale x w (30.0 mm), and a view from the cut side shows all layers bending together
(plateSolid is correct). What the user sees comes from two view bugs:
- V1 the default camera (az -35, el 30) looks from -x / -y: the cut face (keep x <= c or y <= c) always faces +x / +y and the bottom
  face faces -z, so both point away from the camera. With simply supported edges the only visible walls have w = 0, so the layers
  look flat.
- V2 the cut position starts at 0, so the first cut shows "Nothing is left after the cut".

Scope: Results > Plate viewer, ported from the old GUI with V1 / V2 fixed and a review of every view:
- 2-D field map with the field / ply / surface lists (the worst-element list of the report follows the shown field, as in the old
  GUI), colour-scale choice, numerical-noise note.
- 3-D view: true deformed shape, height map, real thickness (colour by ply, fibre angle or field at z), section cut, view presets,
  thickness and displacement factors, max / min markers, bands.
- Path plot (field along a line), node / element query (text on top of the report), eigen mode view with the mode list, animation
  (Play, Stop, Export GIF / MP4).
- Fixes: V1 with a cut on, the camera looks at the cut face (x cut from +x, y cut from +y); a view preset "From below" shows the bottom
  face; V2 the cut position starts at the middle of the plate (a/2 or b/2) and is clamped to the plate.
- Review pass (the "other bugs" part): screenshots of every view x colouring x mesh type (rectangle, exact hole mesh, four-sided
  plate, free outline, sandwich, large deflection, mode shapes, animation frames). Each finding is either fixed in S4b with a test row
  or, if it needs a solver change, written as a ROADMAP row and reported to the user before any change.

Tests first (runGuiTestV3 GV46-): ports of G23-G36, G109, G112, G138, G139 (drawn objects, colours per ply, core grey, cut keeps
x <= 150, frame counts, GIF size, view presets) plus new rows:
- every ply face is displaced by scale x w at the plate centre (the geometric fact behind the report, pinned);
- with a cut on, the cut face's outward normal points towards the camera (V1), for both cut directions; "From below" shows the bottom;
- the first cut keeps material (position a/2 or b/2, V2);
- query text and worst-element list identical to the old GUI for the same field / ply / surface.
Levers as before; runAll(true); docs; one commit. The old GUI keeps its behaviour until S8 removes it (fixing it there would change
code that S8 deletes; say if you want V1 / V2 fixed in the old GUI too).
Estimate: one to one and a half sessions (the review pass may add findings).
Papers: none needed.

### S4b review findings (2026-12-02, old GUI, screenshots of every view on rectangle, sandwich, exact hole mesh, free outline, modes)
View bugs (fixed in the S4b port):
- V1 cut face and bottom face point away from the default camera (confirmed on every mesh and on the sandwich).
- V2 the cut starts at 0 ("Nothing is left after the cut").
- V3 sandwich real-thickness view: the drawn stack is not centred on the mid-plane (core drawn thinner, bottom kept at the true depth),
  so the z axis reads about -40 ... 0.
- V4 a mode shape is drawn the same way in all three 3-D views (the view choice is ignored silently), and an in-plane mode is drawn as
  a normalised w shape (w is about zero, so the plot shows noise scaled to 1).
- V5 free outline: the 2-D map draws edge supports along the bounding box, also where the outline has no edge (cut corner); the section
  cut on triangles is jagged (element-centre rule, inherent; noted, not changed).
Solver findings (not changed without the user's decision):
- M1 natural frequencies on the general meshes (exact hole mesh; same path as the four-sided plate and the free outline) with in-plane
  stabilisation on (default) and supports that leave u, v free (simply supported, clamped): the weak stabilisation springs appear as
  modes 1-3 at 4.7-6.2 Hz ('in-plane'); the rectangular grid does not report them (95 Hz bending first). Without stabilisation the hole
  mesh gives 92.8 Hz, matching the grid with a staircase hole (92.5 Hz). Cause to confirm in plate/private/quadRun (modal path).
- H1 smoothed (patch recovery) stress fields on general meshes show single-node spikes at boundary nodes (height map of sigma_x on the
  hole mesh and on the free outline). Cause to confirm in plateSPR (boundary patches).
Decisions and diagnosis (user 2026-12-02: "Fix M1 and H1"):
- M1 fixed at the root: plateEigQ added the stabilisation springs to free vibration (the grid's plateStab never did); now only buckling
  gets them, as on the grid. Row BP9 (RED first: f1 1.27 Hz against 216 Hz on the four-sided plate, 2.36 against 52.0 Hz on the hole
  mesh, 3.03 against 214 Hz on the free outline); groups BP, BW, BU, BX 34 of 34 after the fix. BP1 had compared the meshes with
  stab = false, so the GUI default was never tested.
- H1 is not plateSPR: every single-ply field is smooth along the hole edge (largest neighbour jump 5-7 MPa over a 60-77 MPa range); the
  needle comes from smoothing a field that picks a different ply in each element ('critical ply', 5 plies on the hole mesh: jump
  33 MPa). Fix in the viewer: fields that select per element (ply stresses with 'critical ply', critical ply number, governing
  mechanism number) are shown and probed with element values, not smoothed or node-averaged, and the title says why.

## S4b outcome (2026-12-02)
Built as planned, with the review findings fixed:
- New results page "Plate: field maps" (gui/private/plv*): field / ply / surface / colour-scale / mode lists, 2-D map (Tag
  v3PlFieldMap; the first tag v3PlMap clashed with the exact-mesh check box), 3-D view (true deformed, height map, real thickness with
  ply / fibre-angle / field colouring, depth z, thickness factor, section cut, view presets incl. "From below"), path plot, node /
  element query (x, y fields + button; clicking comes in S4c), animation with GIF / MP4 export. View settings live in appdata
  plView (not in the model); the report's worst-element list follows the shown field.
- Fixes: V1 the iso camera looks at the cut face (x cut from +x, y cut from +y); V2 a cut starts at the middle and a new cut
  direction restarts there; V3 the real-thickness stack is centred on the mid-plane (zDraw = ex (cumsum(t) - h/2)); V4 mode titles
  name the one-view rule and what an in-plane mode shows; V5 free-outline supports drawn only where the outline has an edge
  (plPrevOnOutline). H1 rule in plvValues: per-element ply choices (critical ply, critical ply number, governing mechanism) are
  drawn and probed with element values. M1 fixed in plate/plateEigQ (no stabilisation springs in free vibration), which also
  corrects the old GUI's frequencies on the general meshes. The old GUI keeps V1-V5 and the H1 smoothing until S8 removes it.
- Shared overlays (plPrevOverlay) for the preview and the 2-D map; guiFields('view') is the view table (plvFields would have been
  a dryer pair), plvCtl makes dropdowns and check boxes.
- Tests: AL10 (every ply face moves by scale x w) and BP9 (RED first: spring modes 1.27 / 2.36 / 3.03 Hz on the four-sided plate,
  hole mesh, free outline); GV46-GV55 written first (RED: no page 12). Test fixes on the way: GV51 read patches that the redraw had
  deleted, GV52 compared the last nine characters of '(bending)' with eight. Final: GV46-GV55 10 of 10 incl. GV47 the plate report
  with the field sigma_x shown identical to the old GUI's.
- Levers: complexity <= 9 (plv3D, plvAnim, plvMap, plvPath, plvSolid split); dryer 23 pairs, all old GUI <-> port; pkgtool ALL CHECKS
  PASSED, MODULES regenerated.
- Next: S4c (click-to-place on the preview and the maps, query by click).

## S4c plan (written 2026-12-02, approved by the user 2026-12-05)
Scope: clicking on the plate (the last part of S4). Old GUI: onPlateClick, clickOnPlate, clickSnap, snapToMesh, clickEdit,
triClickVertex, triDragStart / triDragEnd, triNewOutline, probeAt, queryAt.
- Analysis > Plate preview: a click-mode list (place point support of the chosen type, delete the nearest support, add point load,
  add outline vertex, move outline vertex by press-drag-release) with the support type list and "snap to grid" check box; button
  New outline (empties the vertex list and switches to add vertex). A click outside the plate (rectangle, four-sided outline or free
  outline) does nothing; point supports on the four-sided plate and the free outline move to the nearest mesh node.
- Results > Plate: field maps: a click on the 2-D map probes the shown field (status line, the old GUI's probe text: interpolated
  nodal, smoothed or element value; the H1 rule applies) or queries the node and element (the S4b query, now by click).
- Pure function gui/private/plateClick(p,mode,x,y,o) -> p (on-plate test, snap, edit; o = support type, snap flag): the GUI callback
  only reads the click point and calls it, so the rules are tested without a window. The model then goes through plateChanged as
  every other plate edit.
Tests first (runGuiTestV3 GV56-), ports of G90, G114, G121, G122, G133-G135 plus new rows: place / delete a support and add a point
load by click write m.plate; a click outside the plate changes nothing; snap to grid lines; four-sided plate and free outline: the
clicked support lies on a mesh node; add, drag and New outline on the free outline; probe text identical to the old GUI's for the same
point and field (grid and general mesh); a critical-ply field probes the element value (the old GUI smoothed across plies, H1, so no identity there); query by click equals the query by the x / y fields.
Levers as before; runAll(true); docs; one commit. After S4c the plate is complete (S4); next S5 (studies).
Estimate: half a session. Papers: none needed.

## S4c outcome (2026-12-05)
Built as planned, with these points:
- Pure gui/private/plateClick(p,mode,x,y,o) with plateClickVertex (new outline, add vertex, move), plateOnPlate, plateClickSnap
  (mesh node on the four-sided plate and the free outline, grid node when snap is on) and plateClickEdit (support, delete nearest
  within 5 % of the larger side, point load). plateMeshNodes builds the preview mesh once for the preview and the snap.
- Analysis > Plate: a click bar above the preview (click mode, default "no action"; type of a clicked support, the old four types;
  "snap to node"; New outline). plateClickCb only reads the point (clickPoint: a struct event is a scripted click), calls
  plateClick and, if the plate changed, plateChanged; a move picks the vertex at the press and places it at the release.
- Results > Plate: field maps: a list "Click on map: probe / query / no action"; plvClick probes the shown field (plvProbe, the old
  GUI's text and + marker) or queries node and element (the query point fields follow the click, then plvQuery).
- Bug found on the way (S4b): on the plain grid the path plot of w, u, v, beta failed (nodal values passed as a column where
  plateProbe interpolates on the node grid; GV53 had run on the hole mesh only). One sampler plvSample for path and probe fixes it.
- Overlays of the preview and the map no longer catch clicks (HitTest off in plPrevOverlay).
- Tests: GV56-GV67 written first (RED: no click-mode lists). Final 12 of 12: probe text identical to the old GUI's on the grid
  (sigma_x element value, w) and on the exact hole mesh (w, Nx patch recovery); a critical-ply field probes the element value (H1);
  query by click = query by the fields; place / delete / load, outside clicks change nothing, snap, mesh nodes (G134, G135), add
  vertex and its refusal (G114), New outline (G121), move (G122), four corner supports (G133). runGuiTestV3(verbose,group) runs one
  group; the file-dialog stubs are one helper (guiStubs).
- Levers: complexity <= 9 (largest plateClickSnap and plateOnPlate, 9); dryer 23 pairs, all old GUI <-> port; pkgtool ALL CHECKS
  PASSED, MODULES regenerated; runAll(true): dependency check 962 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of
  39, runGuiTest 154 of 154, runGuiTestV3 67 of 67.
- S4 (the plate) is complete. Next: S5 (studies).

## S5 plan (written 2026-12-05, approved by the user the same day: study dropped on input changes; batch run moved to S7, where File > Open builds the model-file loading it loops over)
Scope: the old Studies tab (12 study kinds, random-input table, test data, batch run, CSV export; old GUI runStudy, studyDispatch,
stSweep, stSensitivity, stMonteCarlo, stPlateMC, stReliability, stDoe, stBasis, stPooled, rvFromTable, rvFromSD, addRv, deleteRv,
batchRun, exportStudy, apStudy) as a question-first page. No new physics: every number comes from the existing study/ functions.
- Model: m.study = the old model file's study part word for word (kind, par, target, from, to, n, out, delta, rv, mcN, seed, ult,
  data, modcv, corr; defaults = the old start-up values); modelImportOld reads it. m.res.study = the last study (table, column names,
  status text, plot data); dropped when the laminate or the plate changes (the old GUI kept a stale table: deviation, so a shown
  study always belongs to the current inputs).
- Analysis > Studies: first a question, then only the inputs that question needs; the method list under it holds the old kinds:
  1 "How does a result change with one input?"  Parameter sweep (parameter, target, from / to / points, result).
  2 "Which inputs matter?"  Sensitivity (one at a time, step %) | Design of experiments: 2-level, 3-level, central composite,
    Box-Behnken (factors = rows of the random-input table, low / high = value -/+ CoV).
  3 "How likely is failure, with scatter in the inputs?"  Monte Carlo | Monte Carlo (plate) | Reliability FORM / SORM |
    Reliability (plate) (random-input table with Add / Delete / From material SD, correlations, samples, seed, ultimate too;
    the plate kinds need a solved plate).
  4 "What design values do my test data give?"  Basis values (one sample; modified CV) | Basis values (batches, environments).
  One Run button; the result goes to Results > Studies.
- Results > Studies: the plot (sweep line, tornado bars, probability-of-failure curve, DOE effects, basis-value fit) and the table,
  Export CSV (the old Export study CSV). File > Batch run model files... (one row per file: hash, Ex, Ey, Gxy, nuxy, h, max FI; the
  window's model is kept), as planned for S5.
- Pure gui/modelStudy(m) -> result (T, colN, msg, plot data): ports of studyDispatch and the st* compute parts; drawing in private
  study* files from the result, so the rules are tested without a window (twice the same result with the same seed).
Tests first (runGuiTestV3 GV68-), ports of G61-G68, G77, G80, G88, G129-G131, G142 plus new rows:
- TEXT IDENTITY: status line and study table identical to the old GUI for each of the 12 kinds (same inputs, same seed, small
  sample counts; times masked), including two refusals (correlation outside -1 .. 1; plate study before a solve).
- the question list shows only the inputs of the chosen question; modelStudy is pure; a laminate change drops the shown study;
  Export CSV writes the table; batch run gives one row per file and keeps the window's model.
Split: S5a sweep, sensitivity, design of experiments, basis values (laminate only, no random sampling); S5b Monte Carlo, reliability,
the two plate kinds, From material SD, correlations, batch run. One commit each.
Levers as before (complexity <= 9; dryer only old GUI <-> port pairs; pkgtool; runAll(true)); docs.
Estimate: S5a half a session, S5b half a session. Papers: none needed (no new physics).
Questions for the user: (1) drop a shown study when the inputs change (recommended) or keep the old behaviour; (2) batch run in S5
under File (as planned) or with the other File items in S7.

## S5a outcome (2026-12-05)
Built as planned for sweep, sensitivity, design of experiments and basis values, with these points:
- Model: m.study = the old model file's study part (gui/private/studyDefault: the old start-up settings), read by modelImportOld
  (studyImport); m.res.study = the last study, dropped by every laminate analysis (refreshLaminate) and every plate edit
  (plateChanged), as the user decided.
- Analysis > Studies (guiStudies): question list, method list (the old kinds), blocks shown per question (studyView: sweep;
  result and step; random inputs / factors with Add / Delete; test data with modified CV); the plain controls are guiFields entries
  (modelEdit writes them without re-analysing; plCtl got a 'text' kind). Run study (studyRun) switches to Results > Studies
  (page 13: plot, table, Export CSV).
- Pure gui/modelStudy with studySweep, studySens, studyDoe, studyBasis, studyPooled, studyRv; drawing studyDraw, studyDrawBasis,
  studyDrawDoe. The question "How likely is failure, with scatter?" lists its four methods; Run says they come in S5b.
- Bug found by the identity test while building: the design was chosen with contains(kind,{...}) (one logical), so every design ran
  as a 2-level factorial; fixed.
- Tests: GV68-GV79 written first; the code was written before the first run of the new rows, so RED was shown afterwards on the
  committed GUI (the gui/ changes stashed): "no question list". Final 12 of 12: status line and table identical to the old GUI in
  16 scenarios (3 sweeps, 2 sensitivities, 5 designs incl. the Box-Behnken refusal for two factors, 3 basis-value cases incl. a
  refusal, pooled CMH-17 Example 1); plots (G61, G62, G68, G132); modelStudy pure (the plot data holds the fit's predict handle,
  new per call, so it is compared without it); Export CSV (G63); a laminate or plate change drops the study; random-input buttons
  (G88); import of the study part.
- Levers: complexity <= 9 (modelImportOld 10 -> study part moved to studyImport); dryer 24 pairs, all old GUI <-> port (new:
  rvFromTable <-> studyRv; a one-line studyResult builder paired with mkEx and was inlined); pkgtool ALL CHECKS PASSED, MODULES
  regenerated; runAll(true): dependency check 982 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of 39, runGuiTest
  154 of 154, runGuiTestV3 79 of 79.
- Next: S5b (Monte Carlo, reliability, the two plate kinds, random inputs from material SD, correlations).

## S5b outcome (2026-12-05)
Built as planned (batch run moved to S7, user decision), with these points:
- Question "How likely is failure, with scatter in the inputs?": Monte Carlo and FORM / SORM of the laminate and of the solved plate
  (studyMC, studyBasisLam, studyPlateMC, studyRel, studyPlateIn, studyCorr: ports of stMonteCarlo, stPlateMC, stReliability,
  corrFromText); Monte Carlo block (samples, seed, ultimate too, correlations, Random inputs from material SD: studyEdit 'sd', port of
  rvFromSD); a cancelable progress dialog for Monte Carlo (studyProgress, port of mcProgress; modelStudy(m,o) takes o.progress and
  stays pure without it). Plots: studyDrawMc, studyBars (tornado and importance bars).
- modelStudy picks the method's function from studyLists (L.fns) instead of a switch (complexity 5); all study functions take
  (m, opt, oName, o).
- Deviation: the plate kinds use the solved plate of the current inputs (m.res.plate, dropped at every change) and are refused before
  a plate solve ("solve the plate first (Analysis > Plate)"); the old GUI kept the last solved plate input (S.Pin) after changes.
- Tests: GV80-GV86 written first (RED: no sample field). Final 7 of 7, and GV68-GV79 still 12 of 12: status line and table identical
  to the old GUI for Monte Carlo (first-ply, ultimate, correlated), two refusals (rho 1.5; row 5 of 2), FORM / SORM (independent,
  correlated), plate Monte Carlo (50 samples) and plate FORM / SORM; plots, MC samples CSV (200 rows, column lambda; G66), From
  material SD (G77), modelStudy pure for Monte Carlo (same seed).
- Levers: complexity <= 9 (studyDraw 10 -> studyDrawMc); pkgtool caught two transposes followed by a quote on one line (its known
  blind spot), rewritten with (:); dryer 25 pairs, all old GUI <-> port (new: corrFromText <-> studyCorr); MODULES regenerated;
  runAll(true): dependency check 991 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154,
  runGuiTestV3 86 of 86.
- S5 (studies) is complete. Next: S6 (layup optimisation page).

## S6 plan (written 2026-12-05, approved by the user 2026-12-09 with both recommendations: kept across a layers change, dropped when its inputs change; material chosen by name)
Scope: the old Layup optimisation tab (roadmap F3; old GUI runLayupOpt, drawLayup, useLayup, exportLayup, apLayupOpt). No new physics:
every number comes from study/layupOptimise (exact branch and bound over symmetric stacks of 0_2, +-theta, 90_2).
- Model: m.lo = the old model file's lo part word for word (obj, plies, mat, t, sf, contig, min10, outer, n090, share, mn, ang;
  defaults = the old start-up values); modelImportOld reads it. m.res.lo = the last optimisation with the signature of its inputs
  (materials, loads, environment, failure settings, plate a and b): shown only while they are unchanged. A change of the layers
  keeps it (Use this layup must not wipe the table it came from); the old GUI kept the table after any change.
- Analysis > Layup optimisation: objective (maximum buckling load, maximum first-ply failure load, maximum of the smaller, fewest
  plies, stiffest), plies (or a range for the fewest plies), material (a list of the project's materials by name; the file keeps the
  row number), ply t, safety factor; folded "Design rules" block (allowed angles, max contiguous, 10 % rule, +-45 outside, no 0/90
  contact, max share, half-waves); one line saying what it uses (plate a x b of Analysis > Plate, the laminate loads, environment
  and failure settings; a mechanism criterion searches with Tsai-Wu, as in the old GUI). Run optimisation.
- Results > Layup optimisation (page 14): the best stack drawn with the critical ply outlined, the designs table (layup, objective,
  buckling and failure factors, governs, stiffness index, the five criteria, critical ply, ply t for factor 1), Use this layup
  (selected or first design into the layer table, then the laminate analysed: step 1 shows it), Export CSV.
- Pure gui/modelLayupOpt(m) -> result (table data, column names, status text, stack data): port of runLayupOpt's compute part; the
  drawing in a private file.
Tests first (runGuiTestV3 GV87-), ports of G71-G75, G140 plus new rows:
- TEXT IDENTITY: status line and designs table identical to the old GUI for: default objective (maximum of the smaller), failure,
  buckling, stiffest with allowed angles 0 30 60 90, fewest plies over a range, design rules on (10 % rule, +-45 outside, no 0/90
  contact, max share 60 %), shear and compression (G140), a mechanism criterion (searched with Tsai-Wu), and two refusals (plies not
  a number; no design satisfies the rules).
- Use this layup writes m.layers and the table stays; a material, load or plate-size change drops the shown optimisation;
  modelLayupOpt is pure; the old model file's lo part is imported.
Levers as before (complexity <= 9; dryer only old GUI <-> port pairs; pkgtool; runAll(true)); docs; one commit.
Estimate: half a session. Papers: none needed (no new physics).
Questions for the user: (1) keep a shown optimisation across a layers change and drop it when its own inputs change (recommended)
or keep the old behaviour; (2) choose the material by name in a list (recommended; the model file keeps the row number) or keep the
row-number field.

## S6 outcome (2026-12-09)
Built as planned, with the user's two decisions:
- Model: m.lo = the old model file's lo part (loDefault: the old start-up settings), read by modelImportOld (one helper oldPart for the
  study and lo parts, replacing studyImport); m.res.lo = the last optimisation with the signature of its inputs (loSig: materials,
  loads, environment, per-material hygro data, failure settings, nonlinear shear, plate a and b); loKeep keeps it through a laminate
  analysis or a plate edit while they are unchanged, so Use this layup and a mesh change keep it, a load or plate-size change drops it.
- Analysis > Layup optimisation (guiLayupOpt): objective, plies, material by name (loMats keeps the list in step with the materials;
  the file keeps the row), ply t, safety factor; folded Design rules block; what the search uses; Run optimisation (loRun).
- Results > Layup optimisation (page 14): stack with the critical ply outlined (loDraw), designs table, Use this layup (loUse: the
  layer table, analysed, step 1 shown), Export CSV (loExport, the shown table's column names as in the old GUI).
- Pure gui/modelLayupOpt with loTable (port of runLayupOpt; a mechanism criterion searches with Tsai-Wu).
- Bug found by the tests while building: the new controls first had the prefix v3Lo, and modelEdit's "settings only" rule
  startsWith(tag,'v3Lo') also caught the load fields v3Load1-6, so load edits stopped re-analysing; the prefix is now v3Op (GV92
  failed for this reason). A constant column-name function paired with plvFieldNames in dryer and was inlined.
- Tests: GV87-GV94 written first (RED: no objective list). Final 8 of 8: status line and designs table identical to the old GUI for
  maximum of the smaller, failure, buckling, stiffest with angles 0 30 60 90, fewest plies 16-32, design rules on, shear and
  compression (G140), a mechanism criterion; two refusals (status only: after a refusal the old GUI keeps an older table, v3 drops a
  stale one); stack and columns (G71, G74), Use this layup (G72), drop / keep rules, Export CSV (G75; the test reads it with a fixed
  delimiter, the mode texts contain commas), modelLayupOpt pure, import of the lo part (G73).
- Levers: complexity <= 9; dryer 25 pairs, all old GUI <-> port; pkgtool ALL CHECKS PASSED, MODULES regenerated; runAll(true):
  dependency check 1003 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154, runGuiTestV3
  94 of 94.
- Next: S7 (File / View / Help menus: open / save with old files, examples, export report Word / PDF, export CSV, batch run, text
  size, about).

## S7 plan (written 2026-12-09, approved by the user the same day with the three recommendations: old model-file format, no "Hide input panel", batch run on Results > Studies)
Scope: the File / View / Help menus of the workflow GUI, porting the old GUI's top-row buttons and file functions (saveModelGui,
loadModelGui, applyModel / ap*, collectModel, collectResults, apReproduce, exportReport, exportMats, batchRun, fitWindow,
showGuide). No new physics.
- File > Open model...: an old model file (loadModel) into the workflow model: modelImportOld grows from the plate / study / lo parts
  to every part (materials table, layers, loads, environment incl. the per-material k3 / D3 / Mm lists -> m.matHyg, failure
  settings incl. mechanisms and nonlinear shear, free-edge width, imported statistics, view choices that still exist); the model is
  analysed, then the saved results are re-computed and compared (port of apReproduce: laminate, and the plate when the file has a
  plate result): status "Model loaded. Results reproduce ..." or the deviation; a file that cannot be analysed is reported as such.
- File > Save model...: the old model-file format (saveModel: inputs, results, notes, meta with the input hash) written from the
  model by a new modelExportOld(m) (inverse of modelImportOld), with the note prompt; refused while the inputs have an error. Both
  GUIs then read each other's files, and the same inputs give the same input hash in both until S8.
- File > Export report...: Word / PDF (Report Generator) or text, with the model fingerprint (modelSummary) and the plots of the
  Results pages that have content (port of exportReport; text only without the Report Generator, as before).
- File > Export materials (CSV)... (port of exportMats), next to Materials...; File > Batch run model files... (port of batchRun as
  a pure modelBatch(files, m): one row per file with hash, Ex, Ey, Gxy, nuxy, h, max FI or the failure reason; the window's model is
  untouched; the table appears on Results > Studies with Export CSV).
- View > Text size (exists), View > Maximise window (port of fitWindow). Help > Plate guide (port of showGuide, plateGuideText),
  Help > About (exists). Not ported: "Hide input panel" (the workflow GUI has no side panel).
Tests first (runGuiTestV3 GV95-), ports of G20, G20b, G21, G22, G41, G47, G49, G51, G53, G56, G58, G59, G60, G64, G67, G69, G70, G73,
G77, G105 and the window parts of G89, plus new rows:
- ROUND TRIP: v3 model -> Save -> Open gives the same inputs (isequaln of the model without results) for the default model, the
  sandwich example, a free-outline plate with supports and loads, a hot / wet gradient with per-material k3, a mechanism criterion with
  nonlinear shear, and study / optimisation settings.
- CROSS-LOAD: a file saved by the old GUI opens in v3 with the laminate report and plate text identical to the old GUI's (several
  scenarios incl. an old-version file such as the G84 fixture); a file saved by v3 opens in the old GUI with the same texts; the same
  inputs saved by both GUIs carry the same input hash.
- modelExportOld / modelImportOld are inverse and pure; batch run gives one row per file and leaves the model unchanged.
Split: S7a open / save / reproduce / cross-load (the larger part); S7b report export, materials CSV, batch run, maximise, plate guide.
One commit each. Levers as before (complexity <= 9; dryer only old GUI <-> port pairs; pkgtool; runAll(true)); docs.
Estimate: S7a about half a session to a session, S7b half a session. Papers: none needed.
Questions for the user: (1) save in the old model-file format (recommended: one format for both GUIs, hashes and compareResults keep
working; S8 can add fields later) or a new format for the workflow GUI; (2) drop "Hide input panel" (recommended: no side panel any
more); (3) batch-run results on Results > Studies (recommended) or a page of their own.

## S7a outcome (2026-12-09)
Built as planned (open / save / reproduce / cross-load), with these points:
- modelImportOld reads every part of an old model file: matsUpgrade (port of apMaterials: older 20 / 22 / 24 / 26 / 28-column
  material tables padded; libByName), envImport with hygImport (comma lists k3 / D3 / Mm -> m.matHyg), failImport (criterion,
  mechanisms, nonlinear shear), fe, matStats, plateImport (the S4a plate code moved out), study, lo and the old view choices (new
  model field m.view, kept only for the file and its input hash). It imports over the current model, so settings that old files do
  not hold (large deflection, mode count) stay, as in the old GUI.
- modelExportOld writes the old collectModel layout (field order and types), with hygList turning m.matHyg back into the comma lists;
  modelResultsOld = collectResults. File > Open model (fileOpen, fileReproduce: port of loadModelGui, applyModel, apReproduce, the plate
  solved again when the file has a plate result) and File > Save model (fileSave: port of saveModelGui, note prompt, refused while
  stale).
- Format limits (one each way): a per-material k3 / D3 / Mm given for only some materials cannot be written in the old comma list
  and is saved as '' (the old format has no material names there); a file whose list has another number of values than materials
  is refused at Open with the reason (the old GUI loaded it and refused at the analysis).
- Tests: GV95-GV103 written first (RED: no menu items). Final 9 of 9: old files open in v3 with the old GUI's status line, laminate
  report, info line and plate text (default; sandwich with a solved plate, reproduced; hot / wet with k3, D3, Mm and the refusal of
  a short list; mechanism criterion with nonlinear shear and free-edge width; free outline with mesh mode and transient settings; a
  24-column material table; tampered results "do NOT reproduce"); a file that cannot be analysed is reported (G20b); six round trips
  v3 -> file -> v3 give the same inputs; the same inputs carry the same hash in both GUIs and a v3 file reproduces in the old GUI;
  modelExportOld pure and inverse to modelImportOld; no save while stale (G20); the save status line.
- Levers: complexity <= 9 (envImport 10 -> hygImport); dryer 25 pairs, all old GUI <-> port; pkgtool ALL CHECKS PASSED, MODULES
  regenerated; runAll(true): dependency check 1015 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of 39, runGuiTest
  154 of 154, runGuiTestV3 103 of 103.
- Next: S7b (export report Word / PDF / text, export materials CSV, batch run on Results > Studies, maximise window, plate guide).

## S7b outcome (2026-12-09)
Built as planned:
- File > Export report (fileReport, port of exportReport: Word / PDF with modelSummary and the input hash of modelExportOld, the plots
  of the Results pages with content, text only without the Report Generator; refused while stale), File > Export materials (CSV)
  (fileExportMats, port of exportMats), File > Batch run model files (fileBatch with the pure gui/modelBatch, port of batchRun: each
  file read into a copy of the model; the table on Results > Studies as a study of kind 'Batch run', user decision; the status line
  points to this page's Export CSV instead of the old "Export study CSV" button), View > Maximise window (viewMaximise, port of
  fitWindow), Help > Plate guide (helpGuide, port of showGuide). Not ported: Hide input panel (user decision).
- Tests: GV104-GV108 written first (RED: menu items missing). Final 5 of 5: Word report with the saved model's hash, the report text and
  the plots, PDF with the hash (G59, G60); unwritable report and stale inputs reported (G22); materials CSV read back with the same
  names; batch rows identical to the old GUI's for example 1 and the sandwich, a failed row for a file that cannot be analysed, the
  window's model unchanged (G69); maximise and the plate guide equal to the old GUI's guide window (G89). Test fixes on the way: the
  materials check first also demanded the statistics read back row for row (the importer does not mirror them; the old test checks the
  rows only); the guide check first called plateGuideText, which pkgtool forbids in validation.
- Levers: complexity <= 9 (studyDraw 10 -> studyDrawPooled); dryer 26 pairs, all old GUI <-> port (new: fitWindow <-> viewMaximise);
  pkgtool ALL CHECKS PASSED, MODULES regenerated; runAll(true) (the first run was killed from outside in group BS and repeated):
  dependency check 1022 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154, runGuiTestV3
  108 of 108.
- S7 is complete. Next: S8 (switch the entry point, delete the old GUI, port the rest of runGuiTest; plan it first).

## S8 plan (written 2026-12-09, approved by the user the same day with the three recommendations: golden text files, GV numbers tagged with G ids plus a traceability check, split S8a / S8b / S8c)
Scope: the last slice. Switch the entry point, delete the old single-function GUI (CLT_Laminate_Analyzer.m, 3717 lines), finish
porting runGuiTest, make the identity proofs independent of the old GUI, callback coverage, levers, docs. No new physics.

### Map of the old G rows (151 ids in runGuiTest.m; from the row titles of both tests, each checked against the GV code in S8a)
Ported (about 100):
- Laminate, materials: G1 GV2; G1b, G1c, G48, G50, G52, G125, G126 by the report text identity (GV12, GV21, GV23, GV26, GV27);
  G55 GV29; G76 GV9; G77 GV85; G82 GV27; G83 GV28; G85 GV3; G86 GV7, GV8, GV106.
- Studies: G61, G62 GV70, GV71, GV75; G63 GV77; G65, G66 GV84; G68, G142 GV73; G80 GV81; G88 GV79; G129 GV83; G130 GV82, GV83;
  G131 GV74; G132 GV72. Optimisation: G71-G75, G140 GV88-GV94.
- File / View / Help: G20 GV102; G20b, G21 GV95, GV98; G22 GV105; G41, G47, G49, G51, G53, G56, G58, G64, G67, G70, G73, G105
  GV96, GV99; G59, G60 GV104; G69 GV107; G89 GV108 (without "hide inputs": user decision S7).
- Plate: G2, G3, G6 GV34; G9, G44 GV35; G12, G13 GV42; G23-G36, G109, G112, G138, G139 GV46-GV55; G38, G39 GV37; G57 GV39, GV45;
  G90, G103, G114, G121, G122, G133-G135 GV59-GV67; G101, G102 GV36; G107, G110 GV38, GV52; G141 GV41 (option 7 only); G147 GV40;
  G149-G151, G153 GV43.
Not ported yet (51; each becomes a GV row, title "GVnnn (Gk) ..."):
- Laminate, materials (7): G54 moisture profile / uptake plots; G78 user-library category; G79 NCAMP PDF import (skipped without
  the PDF, as now); G81 materials without Zt / GIc unused vs used; G84 old nonlinear-shear name lookup; G127 library source label
  ([typical, unsourced]); G137 envelope views (difference, zoom).
- Plate inputs and refusals (16): G4 mesh label follows the notch; G5 notch on the standard mesh flagged; G7 deep notch with an edge;
  G8 notch that does not fit; G11 shape moves the root; G15, G16 point load inside the hole refused; G19 no plate solve while the
  laminate has an error; G37, G104 four-sided / free outline off restores a, b; G40 manual grading off in the Auto modes; G45, G46 RZT
  refusals; G87 plate input buttons; G136 slender-element warning; G152 large-deflection transient on inclined edges refused.
- Plate solves (21): G10 notched strength line and equilibrium shear option; G14 contact width (indentation); G42 notch with an edge
  line load; G43 four-sided with an edge line load; G91 option 7 differs from linear; G93 nine-node hole mesh; G106 four-sided
  buckling and frequencies; G108 free-outline convergence; G111 free-outline transient; G113, G120 V-notch on an outline edge; G115,
  G116, G117 Auto error target (four-sided, free outline, hole mesh); G118 soft support with error target; G119 nine-node large
  deflection; G123 Auto scenario on the free outline; G124 free-outline large deflection; G143 option 7 on general meshes; G144
  imperfection; G145 large deflection with inclined fixed edge.
- Plate result behaviour (7): G17 a strength change updates the kept plate failure load; G18 a density change clears the frequencies;
  G92 a new shear law invalidates the plate result; G125b plate failure check with Puck; G146 transverse-shear rule list; G148 and
  G154 tooltips (shear rule, finite strain).
Rule: where a missing row shows a missing v3 feature, the port is built in S8 when it is small (about 30 lines or less); larger
ones go to ROADMAP "Future possibilities" and the row is listed there, not dropped silently.

### Text identity without the old GUI (golden texts)
- Before the old GUI goes: one recording run writes the old GUI's side of every identity comparison (about 25 GV rows, 32 presets
  in GV12 alone) to validation/golden/gui/<key>.txt (one text file per scenario: readable diffs in git; solve times masked as now).
- The identity rows then compare the v3 text with the golden file (helper goldText(key, text) in validation/private) and must still
  pass: that run proves the golden files equal what the old GUI produced. runGuiTest('record') re-records from v3 after an intended
  change, as runSmokeTest('record').
- Rows that need the old window for more than a text (GV100 same hash in both GUIs, v3 file opens in the old GUI) keep their v3 half
  and compare with a golden hash / saved fixture file.

### Steps
S8a (old GUI still present): golden recorder and goldText; switch the identity rows to golden (RED first: no golden files); port the
   laminate / materials / result-behaviour rows (14) and the plate input / refusal rows (16), each written first against v3.
S8b: port the 21 plate-solve rows (long runs; one check group per area, runGuiTestV3(verbose,'group')).
S8c: CLT_Laminate_Analyzer.m becomes the launcher only (about 10 lines: path setup, guiShell; 'v3' still accepted); old GUI code
   deleted; runGuiTest.m deleted and runGuiTestV3 renamed runGuiTest (one GUI test in runAll); bothGuis / guiSnap_ / old-GUI helpers
   removed; pkgtool section 3 (handle and grid checks of the one-file GUI) removed; comments "used by the old GUI" updated
   (checkMatRanges, layerMaterials, shearPoints). Traceability check: every one of the 151 G ids appears in exactly one or more row
   titles of the new test, or in ROADMAP (a row of the test itself, so a dropped id fails).
   Callback coverage: profile one full GUI test run, list gui/ functions with no executed line; each gets a row or a line in the
   outcome with the reason.
Levers each part: complexity <= 9; dryer 0 pairs after S8c (the 26 pairs are all old GUI <-> port and leave with it); pkgtool ALL
CHECKS PASSED, MODULES regenerated; runAll(true). Docs: CHANGELOG, plan outcomes, START_NEW_CHAT (state, practical notes about the
one-file GUI removed), PROJECT_CONTEXT section 3 (entry point), README usage text (screenshots in W3). One commit per part, no push.
Estimate: S8a about a session, S8b about a session (mostly batch runs), S8c half a session.
Papers: none needed.
Questions for the user: (1) golden texts as one text file per scenario in validation/golden/gui/ (recommended: readable diffs) or one
MAT file; (2) row numbers: keep the GV numbers and tag each row with the G ids it covers, plus the traceability check (recommended:
no renumbering of 108 working rows) or renumber the new test to G1-G154; (3) split S8a / S8b / S8c as above (recommended) or two
parts (ports, then switch and delete).

## S8a outcome (2026-12-09)
Built as planned (golden texts, 30 ports), with these points:
- Golden texts: runGuiTestV3 has a local gold(key, oldFn). runGuiTestV3(verbose,'record') (or (verbose,group,'record')) drives the old GUI
  and writes its side of every identity comparison to validation/golden/gui/<key>; without 'record' the rows compare v3 with the
  files and the old GUI is not read for them. The helpers that compared with the old GUI now take the old side from gold: sameText
  (oldTexts / cmpText), openBoth (oldOpen), plateSame (oldPlate), probeBoth (oldProbe), studyBoth and loBoth (merged into runBoth with
  oldRun / cmpRun), saveBase (oldSave, a golden model file per call, written to the temp folder for the later steps), GV12
  (oldExample), GV29 (oldFreeEdge), GV47 (oldSigmaX), GV107 (oldBatch), GV108 (oldGuide).
- Deviation from the plan: 127 golden files, 80 texts (.txt; a struct of texts is one file with "=== field ===" sections) and 47 .mat
  (study / optimisation tables with numbers and the old GUI's model files, which a text file cannot hold exactly). .gitattributes
  keeps the .txt files LF; the reader also maps CRLF to LF.
- Still on the old GUI until S8c: the second half of GV100 (a v3 file opens in the old GUI) and the old-GUI steps that only set its
  state before a golden call (they are skipped in effect, the golden value is used).
- Ports: GV109-GV122 (laminate, materials, results that follow their inputs: G54, G78, G79, G81, G84, G127, G137, G17, G18, G92, G125b,
  G146, G148, G154) and GV123-GV138 (plate inputs, mesh line, refusals: G4, G5, G7, G8, G11, G15, G16, G19, G37, G104, G40, G45, G46, G87,
  G136, G152); each title starts "GVnnn (Gk)". No missing v3 feature was found; the S8 rule (build small, ROADMAP large) was not needed.
- Bug found by GV110: the first CSV import in a library window opened with nothing selected in its list failed ("Inputs must be the
  same size"): uilistbox Value is {} then, and libList compared it with strcmp. Fixed in gui/private/libList.m. GV9 had not seen it
  because earlier steps had selected a material.
- Test fixes on the way: GV132 first demanded that a, b change with the free outline (the default outline's box is 300 x 200 too; the
  old G104 checks restore and editability only); GV112 first read the status line (in v3 it still shows the import message: no
  Analyze button), now the stale flag; GV119 read the status after resetting the criterion; the B-basis box has no callback (Value
  set directly); two transposes before a quote (pkgtool) rewritten; the first runAll stopped in layupOptChecks because the sed that
  renamed loBoth put 'lo' on the wrong call of a two-statement line; the next run stopped in GV112, where a % comment put into the
  middle of a line had cut off the rest of it (the START_NEW_CHAT lesson again). Both fixed, runGuiTestV3 run again.
- Levers: libList complexity 6; dryer 26 pairs, all old GUI <-> port (the two new pairs loBoth / studyBoth and newV3 / bothGuis merged);
  pkgtool ALL CHECKS PASSED.
- Proved: RED (no golden files: "no golden file for GV29 free edge"); recording run: record 108 of 108 (old GUI side written), check
  108 of 108 against the files; ports run as groups 14 of 14 and 16 of 16; runAll(true): dependency check 1022 files, runValidation
  854 of 854, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154; runGuiTestV3 138 of 138 (run alone after the two test fixes
  above, 3279 s).
- Next: S8b (the 21 plate-solve ports).

## S8b plan (written 2026-12-10, approved by the user the same day with the three recommendations: G141 added, three groups by mesh type, the disconnected-input check as the RED step)
Scope: port the plate-solve rows of runGuiTest that have no GV row yet. Test-only: every control these rows need exists in v3
(v3PlTriEl, v3PlTriH, v3PlOrder, v3PlMap, v3PlQuad, v3PlTri, v3PlMesh / v3PlTarget, v3PlNL / v3PlNLimp / v3PlGreen, v3NlShear,
v3PlContact, v3PlNs0 / v3PlNd0 / v3PlNa0, v3PlShear, v3PlField); no product code is planned. A port that finds a v3 gap follows the S8
rule (built when small, about 30 lines; else ROADMAP).
Correction of the S8 map: G141 (option 7 with large deflection) was listed as covered by GV41, but GV41 runs option 7 without large
deflection. It joins S8b: 22 rows.
Each new row asserts what the old row asserted (status line start and report phrases, drawn objects), driven through the v3 controls
or m.plate plus the v3 buttons, as GV109-GV138; title "GVnnn (Gk) ...". No golden files are needed: the old rows check phrases, not
whole texts.
- portQuadChecks, four-sided plate (4): GV139 (G43) edge line load solves, report "Quadrilateral plate"; GV140 (G106) buckling under a
  compressive edge load and natural frequencies, report "general mesh", mode drawn in the 2-D map and 3-D view; GV141 (G115) Auto error
  target: "ADAPTIVE MESH", "Zienkiewicz-Zhu", mesh line names the start mesh; GV142 (G145) all DOF fixed on the inclined edge solves
  with large deflection ("Solved (large deflection").
- portTriChecks, free outline (8): GV143 (G108) convergence study, note names the triangle mesh; GV144 (G111) transient on the triangle
  mesh (w(t), report block) and Play shows its history (24 frames); GV145 (G113) V-notch on an outline edge; GV146 (G120) V-notch on
  the inclined outline edge 3; GV147 (G116) Auto error target ("ADAPTIVE MESH", "Zienkiewicz-Zhu", "TRIANGLE mesh"); GV148 (G123) Auto
  scenario ("graded toward"); GV149 (G118) soft simple support with the error target; GV150 (G124) large deflection on the triangle
  mesh.
- portHoleChecks, exact hole / notch mesh, sandwich and option 7 (10): GV151 (G10) notched strength line ("NOTCHED STRENGTH along x")
  and the equilibrium shear option; GV152 (G14) point load with a contact width on the sandwich ("Indentation (point load)"); GV153
  (G42) V-notch with an edge line load on the right; GV154 (G93) nine-node hole mesh, max |w| within 5 % of the 4-node value and not
  equal; GV155 (G117) error target adapts the mapped mesh counts, Auto scenario says "rectangular grid only"; GV156 (G119) nine-node
  hole mesh with large deflection; GV157 (G144) large deflection with a 0.01 mm imperfection under edge compression ("initial
  imperfection (X79)"); GV158 (G91) option 7 differs from the linear plate (max |w|), "NONLINEAR IN-PLANE SHEAR", secant-ratio field
  drawn; GV159 (G141) option 7 with large deflection: "Newton iterations (with large deflection)" and the first-ply line; GV160 (G143)
  option 7 on the four-sided plate, the exact hole mesh (also with large deflection) and the free outline.
Tests first: these behaviours exist, so a row cannot fail for a missing feature. Instead, each group is first run with one input
disconnected on purpose in the test (for example the element choice not set, the large-deflection box left off) and must fail at
the rows that need that input; then the real rows run green. This shows the rows can see the difference. (Recommended over no
check; a mutation run of the plate solver is too slow, hours per group.)
Run time: the solves are heavy (adaptive meshes, nonlinear and transient runs); expected +10 to 15 min on runGuiTestV3 (55 min now).
S8c then removes the old runGuiTest (about 15 min) and the old-GUI windows of the identity rows.
Levers: complexity (no product change expected), dryer (the three groups share helpers: newV3, mcol, a plate-setter as in
portPlateChecks), pkgtool, runAll(true) via runBatch (script written before the run starts). Docs: CHANGELOG, this plan's S8b outcome,
START_NEW_CHAT next step S8c. One commit, no push.
Estimate: half a session to a session (mostly batch runs). Papers: none needed.
Questions for the user: (1) add G141 to S8b (recommended: it was miscounted as covered); (2) three groups by mesh type as above
(recommended: one group re-runs in about 5 min while fixing) or one group; (3) the "disconnected input" check as the RED step
(recommended) or no RED step for pure ports.

## S8b outcome (2026-12-10)
Built as planned: 22 rows in three groups, test-only (no product code changed).
- portQuadChecks GV139-GV142 (G43, G106, G115, G145), portTriChecks GV143-GV150 (G108, G111, G113, G120, G116, G123, G118, G124),
  portHoleChecks GV151-GV160 (G10, G93, G119, G117, G42, G144, G14, G91, G141, G143; numbered in run order, so they differ from the
  plan's list). Shared helpers: plateWin (a v3 window on Analysis > Plate), plRep, plSet, plW (max |w| from the solved plate in the
  model: the report prints 5 digits, too few for option 7 at the default pressure), box.
- RED as planned: box skips the controls named in appdata cltGuiTestRed. With the outline, free outline, exact mesh, option 7,
  notched strength, imperfection and contact width disconnected, all 22 rows fail; three rows that passed in the first RED run were
  tightened to check what the old row meant: GV142 (G145) and GV144 (G111) also need "Quadrilateral plate" / "TRIANGLE mesh" in the
  report, GV153 (G119) needs "MAPPED mesh". The hook stays (a few lines) so the RED check can be repeated.
- Deviations: GV140 checks the drawn mode shape as GV52 does (field 22, 3-D title "Mode 1", children in both views): on the general
  mesh the views hold graphics data objects, not the patches the old row counted. Test fixes on the way: the report was read after
  large deflection was switched off (that clears it; GV150); the 4-node w of GV152 was read before solving again with the 5/6 shear
  rule.
- Found, not fixed (ROADMAP): X94 the plate header says FSDT/MITC4 also for nine-node meshes (old GUI too); X95 a V-notch on an
  outline edge with the free outline off is refused with an index error message.
- Levers: dryer 26 pairs, all old GUI <-> port; pkgtool ALL CHECKS PASSED; dependency check 1022 files; no product code, so
  runValidation, smoke, benchmarks and the old runGuiTest (all green after S8a) were not run again.
- Proved: RED 22 of 22 rows fail with their inputs disconnected; groups 4 of 4, 8 of 8, 10 of 10; runGuiTestV3 160 of 160 (3330 s).
- Next: S8c (switch the entry point, delete the old GUI, rename runGuiTestV3 to runGuiTest, traceability check of the G ids,
  callback coverage).

## S8c plan (written 2026-12-10, approved by the user the same day with the three recommendations; user: one check at the end of both parts, not one per part)
Scope: the last part of W2b. The workflow GUI becomes the only GUI; the tests and tools stop depending on the old one. No new physics.

Inventory (what depends on the old GUI today): CLT_Laminate_Analyzer.m (3717 lines; the launcher line and the path setup stay);
validation/runGuiTest.m (154 rows); runGuiTestV3 (bothGuis, the old-GUI side inside gold(), GV100's second half, saveBase's old
Save); runAll (two GUI tests); devtools/pin/guiSnap_.m (X40 proof tool for the one-file GUI); devtools/pkgtool.py section 3 (handle
and grid checks of the one-file GUI); comments "used by the old GUI" in gui/checkMatRanges, layerMaterials, shearPoints, numList;
gui_helpers/tooltipTable (called only by the old GUI); docs (README usage, PROJECT_CONTEXT section 3, START_NEW_CHAT notes about the
one-file GUI). docs/tdd/*.md and old plans are history and stay.

Part S8c1, while the old GUI still exists (so every step can be checked against it once more):
- Golden API without the old GUI: gold(key, oldFn) becomes goldCheck(key, newValue): it returns the golden value, and in record mode
  writes newValue (the v3 value) instead. runGuiTest('record') then re-records from v3 after an intended change, as
  runSmokeTest('record'). Each of the 12 helpers computes its v3 value first, then compares; the old*() functions go. Proof: the
  same 127 files, unchanged (git diff empty), and all rows green, with the old GUI never opened (a check counts its windows).
- GV100's second half (a v3 file opens in the old GUI) becomes: a v3 file reopens in v3 and reproduces; the hash of the same inputs
  equals the golden hash of the old GUI's file (kept).
- G tags in every title: the rows ported before S8a get the ids of the S8 map in their titles, e.g. "GV34 (G2, G3, G6) ...".
- Traceability row GV161: the 151 old ids (a frozen list in validation/golden/gui/g_ids.txt) each appear in a row title, else in a
  short list of ids dropped by a user decision (only the "hide inputs" part of G89, whose id stays with GV108). It is computed from
  the titles of the run, so a dropped or renamed row fails it.
Part S8c2, the switch:
- CLT_Laminate_Analyzer.m: header (usage, features of the workflow GUI), path setup, guiShell; 'v3' still accepted (ignored) so old
  scripts keep working. The rest (3700 lines) deleted.
- validation/runGuiTest.m deleted; runGuiTestV3 renamed runGuiTest (file and function; rows keep their GV numbers); runAll runs one GUI
  test; bothGuis and the old-GUI helpers of the test removed.
- devtools/pin/guiSnap_.m deleted; pkgtool section 3 removed (the GUI is many files now, checked by the general rules);
  gui_helpers/tooltipTable deleted if nothing calls it then (dead-code sweep with pkgtool's dependency data over all modules).
- Callback coverage: one profiled run of the GUI test (profile on, runGuiTest, profile info); every gui/ function with no executed
  line is listed. Each gets a row when one control push reaches it (up to about 10), else a line in the outcome and a ROADMAP row.
- Levers: complexity <= 9 (launcher trivial); dryer 0 pairs (the 26 pairs leave with the old GUI); pkgtool ALL CHECKS PASSED and
  modules (MODULES.md loses the old GUI); runAll(true) once at the end (about 85 min: the old runGuiTest and the old windows go).
- Docs: README usage and module line, PROJECT_CONTEXT section 3, START_NEW_CHAT (state, next step W3, practical notes about the
  one-file GUI and guiSnap_ removed, runGuiTest notes), CHANGELOG, this plan's outcome. Two commits (S8c1, S8c2), no push.
Estimate: S8c1 half a session, S8c2 half a session to a session (mostly the profiled run and runAll).
Papers: none needed.
Questions for the user: (1) record mode after the switch re-records from v3 (recommended: golden files can follow an intended text
change, e.g. ROADMAP X94) or no record mode (files edited by hand); (2) callback coverage: rows for up to about 10 uncovered callbacks,
the rest listed and in ROADMAP (recommended) or rows for all; (3) keep accepting CLT_Laminate_Analyzer('v3') (recommended: one line,
old scripts and docs keep working) or remove it.

## S8c outcome (2026-12-10)
Built as planned, one check at the end of both parts (user decision), one commit for both parts.
- S8c1: gold(key, fn) now returns the golden value and, in record mode, writes fn() = the current GUI's value (model files of the
  old GUI are test inputs and are never re-recorded). Every old-GUI step left the test (bothGuis, old* helpers, pushText, oldField,
  oldBelow; the old-side state edits in the groups). GV100's second half: a v3 file opens again and reproduces. Old row ids in the
  titles of the rows ported before S8a ("GV34 (G2, G2b, G3, G6) ..."); traceability row GV161 against validation/golden/gui/g_ids.txt
  (the 151 ids, frozen from the old test before its deletion).
- S8c2: CLT_Laminate_Analyzer.m is the launcher (header plus guiShell; 'v3' still accepted); the 3717-line v2 GUI, validation/runGuiTest
  (old), devtools/pin/guiSnap_.m and gui_helpers/tooltipTable.m deleted; runGuiTestV3 renamed runGuiTest; runAll runs one GUI test;
  pkgtool section 3 (one-file GUI checks) removed; "used by the old GUI" comments updated; README, PROJECT_CONTEXT section 3,
  START_NEW_CHAT notes.
- Test fixes on the way: the tag script also renamed golden keys that start like titles (GV12, GV29, GV107, and the saveBase keys);
  found by the first runs, keys restored, files unchanged.
- Callback coverage (profiled run): 293 gui functions, 3 never run by the GUI test: plateMatchEdge, plvSolidField, shellNote
  (ROADMAP X97).
- Levers: dryer 0 function pairs (26 before: all old GUI <-> port); pkgtool ALL CHECKS PASSED, MODULES regenerated.
- Proved: runAll(false): dependency check 1019 files, runValidation 854 of 854, smoke 36 of 36, benchmarks 39 of 39; runGuiTest 161 of
  161 (profiled, 3660 s), the old GUI never opened.
- W2b is complete. Next: W3 (release v3.0, README screenshots).
