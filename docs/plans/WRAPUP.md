# Plan WRAPUP: finish the current features, rework the GUI, release v3.0, park the project (written 2026-11-29)

User goal (2026-11-29): wrap the project up and leave further development for later. The current features must have no bugs and
nothing half-done. The GUI needs a rework. The user's complaints: it is too crowded and hard to find things, it has no clear
workflow, and it looks dated. The user chose the scope "workflow redesign + split the code". Workflow: ub-mode for every stage
(plan and wait, tests first, levers, runAll).

## What remains (ROADMAP, 2026-11-29)
Nearly all open rows are EXTENSIONS (new physics, new options, research), not defects: X2-X14, X16-X24, X30-X39, X45-X48, X57,
X70, X76, X77, X81, X87, X88, X90-X92. They stay in ROADMAP "Future possibilities" and are parked. Where a combination is not
supported (e.g. X2 RZT eigenvalues, X19 transient on general meshes, X82 MITC3+ with nonlinear shear, X87 transient on inclined
edges), the code refuses it with a message. That is complete behaviour, provided the message reaches the user clearly (checked in W1).
Items that touch the finished features (handled below): X90 note (finite strain after buckling), X55 (edge-delamination onset
exists only at solver level), X75 (weak tests in the optimiser), X37 (user materials cannot be edited in the GUI), no root README for
the public repository.

## W1 Stabilise (before the GUI work; about one session)
W1a Refusal audit. List every error identifier the solvers raise for an unsupported combination (grep "error('...:..."). For each
    one, one scripted case through the GUI path (plateRun) checks that it ends in a status-line message, not a MATLAB stack trace.
    Rows in group W1 (validation) plus GUI rows. Any refusal that escapes is fixed.
W1b Static sweep. checkcode on every product file: real problems only (unused results of calls, shadowed names, possible wrong
    operators); a list of what was found and fixed.
W1c Honesty items:
    - X90: the finite-strain check box and the plate text say that the option is validated before buckling (Hu Fig. 5 within
      0.3 %) and that after buckling at large strain it may stop at a load maximum, which load control cannot pass.
    - X55: edgeDelamOnset stays at solver level, and the docs say so; or it is shown in the free-edge tab (your choice in W2,
      where that tab is redesigned anyway).
W1d X75 (optimiser test survivors): only if you want it before the release. It strengthens tests and does not fix a known bug;
    otherwise it stays in ROADMAP.

## W2 GUI redesign and code split (largest part; several sessions)
W2a Review and design, before any code:
    - Screenshots of every tab with the example presets.
    - An inventory of the about 350 controls: what each one does, which analysis uses it, and how often it matters.
    - A design page (artifact) with a mock-up for your approval. Layout: a workflow bar 1 Material & layup -> 2 Loads &
      environment -> 3 Analysis (laminate / plate / free edge / studies / optimisation) -> 4 Results.
    - Each step shows only the controls its analysis needs. Advanced options are folded away, with sensible defaults.
    - Units, labels and help texts consistent; plots resize; one status line.
W2b Code structure: CLT_Laminate_Analyzer.m becomes a thin launcher. One app struct (a handle object in the figure) holds the model
    state. Each workflow step is its own file in a new gui/ folder (layer above gui_helpers; pkgtool layering extended). The
    callbacks call the same solver functions as today, so no physics changes.
W2c Proof that nothing breaks:
    - Before the split: guiLog_ (devtools/pin) records the report and plate texts of every runGuiTest scenario. After the split,
      the same texts with solve times masked must be identical.
    - runGuiTest is ported to the new layout. All 148 rows keep their meaning, and controls are found by Tag, not by position.
    - New rows cover the new elements: workflow order, folding and defaults.
W2d Callback coverage on the NEW GUI: profile runGuiTest and list the callbacks that are never executed. Each one gets a GUI row,
    or is removed if it is dead code. Target: every callback executed at least once.
W2e Levers: complexity <= 9 per function, dryer 0 pairs, pkgtool, runAll(true).

## W3 Release (about one session)
- A root README.md for the public repository: what the tool does, requirements (MATLAB R2019b+), how to start it, screenshots,
  validation summary (842 rows against closed forms, 3-D elasticity and published data; what is not validated), license, how to
  cite.
- CITATION.cff.
- The Claude Docs user guide updated to the new GUI.
- A CHANGELOG release section, ROADMAP marked "parked: future possibilities", git tag v3.0.0, and a GitHub release with the
  notes. Push only on your word.

## Order and estimates
W1 (1 session), then W2a design (1 session, ends with your approval of the mock-up), then W2b-W2e (2-4 sessions, each ending green
with runAll), then W3 (1 session). runAll(true) about 30-40 min per stage end. GUI test runs must not share the machine with heavy
MATLAB work.

## Papers
None needed for this plan.

## W1 outcome (2026-11-29)
- W1a refusal audit:
  - Static scan of all 65 GUI callbacks (scratch cbscan.py): every plate analysis (solve, modal, buckling, transient) and the
    laminate analysis run inside a try/catch that puts the solver message on the status line. 22 callbacks reach an error-raising
    helper (gradedLines, plateFieldAtZ, plateAnimFrames, plateProbe, plateSPR) without a try. Each one is checked: the user input
    behind it is limited (grading ratio >= 1, frames >= 2, drawing depth clamped to the laminate), and the rest are internal
    invariants. No user-reachable escape was found.
  - The GUI now tests the refusals of every analysis path: G149 imperfection without compression, G150 buckling without in-plane
    loads, G151 imperfection with transient, G152 large-deflection transient with inclined constraints, G153 option 7 with transient.
    G8, G15, G16, G45, G46 and G80 were there before.
- W1b static sweep: checkcode on 538 product files gives 9 messages, all cosmetic (4 extra commas, 2 growing arrays, 1 alignment, 1
  stale suppression, 1 inv(A)*b in plateT3B). None is a bug; the inv(A)*b is left so that results do not move.
- W1c:
  - X90: the finite-strain check box and the accuracy report say where the option is validated (before buckling, Hu Fig. 5 within
    0.3 %), and that a load maximum may stop the solve after buckling. Rows DY7, G154.
  - X55 stays at solver level for v3.0 (ROADMAP note); the free-edge tab decision moves to W2.
- W1d (X75 optimiser test survivors): not done, stays in ROADMAP (user did not ask for it).
- runAll(true): runValidation 843 of 843, smoke 36 of 36, benchmarks 39 of 39, runGuiTest 154 of 154, dependency check 723 files (G149-G154 passed: no refusal escapes).

## W2a outcome (2026-11-29; waiting for approval)
- Screenshots of all 17 tabs (exportapp, scratch) and a control inventory, about 213 interactive controls. The heaviest screens:
  Geometry & mesh 37, Plate & constraints 29, Failure settings 27, Studies 21, Analysis 18, Laminate 17, Layup optimisation 16.
- Problems found:
  - No workflow: inputs sit on the left and inside right-hand result tabs.
  - Crowded: up to three columns of inputs, plots and text on one screen.
  - Labels and lists are truncated, and the tab strip overflows.
  - Two run buttons, two status lines, and long red status text.
  - The material table needs horizontal scrolling.
  - LAYOUT BUG: Plate > Analysis shows the transient labels without their input fields.
- Design canvas (private artifact, https://claude.ai/artifact/TAmY3ABy7U8EqYmtcDMEAZ), five boards:
  - Board 0: review of today's GUI.
  - Board 1 Material & layup: material list + one form per material instead of the wide table, layup table, stack preview.
  - Board 2 Loads & environment: per-material lists moved to the material form; advanced folded.
  - Board 3 Analysis: type list (laminate, plate, free edge, studies, optimisation); the plate in four short tabs (shape & mesh,
    supports, loads, solve); preview; advanced options folded.
  - Board 4 Results: result list per analysis, key numbers, the validity warning as a banner with an action, report summary.
  - Throughout: menu bar File / View / Help, one status line, one Run button per step.
- Implementation constraint: R2019b components only (uigridlayout, uipanel, uitabgroup, buttons; folding = row height 0 toggled by
  a link-style button).
- W2b detailed plan: docs/plans/W2b.md (user's decisions: free edge into the laminate analysis, material library window, question-first studies).

## W3 outcome (2026-12-12; plan docs/plans/W3.md, approved with the screenshots in git)
- Done on the branch: README.md, docs/USER_GUIDE.md, CITATION.cff, docs/images/*.png (4 screenshots, about 550 kB, taken with
  exportapp from the running window; .gitignore exception !docs/images/*.png), appVersion 3.0.0 and Help > About shows it,
  CHANGELOG release section, ROADMAP header "parked", docs/README.md now the developer guide.
- Left for the user: the GitHub release and any push; the Claude Docs user guide (docs/USER_GUIDE.md is the guide now).
- Before the tag (on main, after X97, X87/X88, X92, X91): runAll(true); write the counts into README.md "Validation" and here;
  update the README "Known limits" if X91 (arc-length) has landed; then git tag -a v3.0.0.
- Merged 2026-12-16 into the release branch: X97, X87/X88, X92, X91 (X91's GUI rows renumbered GV162/GV163 -> GV164/GV165 after
  X97's). Final run on the merge c0bf229: runValidation 894 of 894, runSmokeTest 36 of 36, runBenchmarks 39 of 39, dependency
  check 1052 files, runGuiTest 166 of 166. The first GUI run stopped: its 47 golden model files were ignored by *.mat and missing in
  a fresh worktree; they are now in git (user decision 2026-12-16). Main fast-forwarded and tagged v3.0.0 locally; no push.
