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
