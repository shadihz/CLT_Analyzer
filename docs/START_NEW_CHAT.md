# How to start a new chat

## Setup (once per new chat)
1. Put any newly obtained papers into validation/benchmarks/sources/ under the suggested file names of the ROADMAP section
   "Papers to obtain" (any name works; the suggested one makes the check unambiguous).
2. Claude desktop app -> Code tab -> new session -> choose the folder CLT_Analyzer (this repository) as the working directory.
   Keep the same plugins / skills (ub-mode, ecc, ponytail); MATLAB R2025b must be installed (the MATLAB MCP server is optional; long
   runs use matlab -batch).
3. First message:

> Read docs/START_NEW_CHAT.md and docs/PROJECT_CONTEXT.md sections 1-8 and 10 (8 is the working protocol; 9 and 11 are history),
> then do the start-of-chat checks (including the skills review).
> Today's task: <task, e.g. "Plan X51 (triangle meshes in the GUI)">.

## Start-of-chat checks (Claude does these before the task)
1. `git status` and `git log --oneline -5`: branch main, clean working tree.
2. Papers: list validation/benchmarks/sources/ and compare with ROADMAP "Papers to obtain" (by file name, else by opening the PDF and
   reading its title). Report which arrived and which are still missing; for each arrival offer to add its check (column "For") and to
   move the row out of the list. Also check the memory note papers-to-obtain.
3. Do not run runAll unless asked (about 30 min); quick health check: pkgtool check (command below) and one validation group.
4. Skills review (once per chat, at most about 5 tool calls, report in 10 lines or less, then one question):
   a. Skills in use (section "Skills" below): can any be used more cheaply this chat? (e.g. ub-mode plan inline instead of a
      subagent, ponytail level, review level, group runs instead of runAll, skip a lever the change cannot affect).
   b. Installed but unused skills that could help coding quality or token use (look at the skills list of the session; candidates
      noted below): name the one or two that fit today's task and why.
   c. New skills / plugins: search the catalog (SuggestSkills / SearchPlugins with keywords such as "matlab", "token", "context",
      "refactor", "test") and show install cards for what fits. Never install or enable anything without the user's yes.
   d. Skip anything on the "Declined" list below unless it changed; add the user's new declines there (and commit).

The code, documents and validation data are all in this git repository; the papers (docs/*.pdf, validation/benchmarks/sources/*.pdf)
stay local. Check the full state with `runAll` in MATLAB R2025b (about 30 min; the GUI test about 15 min of it).

## Skills
- In use: ub-mode (workflow for every roadmap step), ecc:plan (plan and wait), ecc:tdd-workflow (RED then GREEN), ponytail (lean
  code, level full, switched on by a session hook), code-review / ponytail:ponytail-review (reviews), MATLAB MCP (short calls only).
- Graphify (installed 2026-11-16, user's wish): ONE structure review at the start of the next chat, before X68. Scope: the code
  and docs only (*.m, docs/*.md, validation/benchmarks/*.source.txt; NOT the PDFs in sources/, which cost much and add little), output
  graphify-out/ (in .gitignore, never committed). Use it for: the hubs (runValidation 3356 lines then, split in X71a; CLT_Laminate_Analyzer 3528 lines),
  the module clusters against docs/MODULES.md and the pkgtool layering, files that belong to another module. Report in 10 lines;
  findings become ROADMAP 'Future possibilities' rows (e.g. splitting runValidation into group files), not changes in that chat.
  Re-run only after a large restructuring; answers to 'where is X / what calls Y' can use graphify-out/ when it exists.
- Installed, not used yet, worth a look for token use and code quality: claude-context-optimizer (cco-budget, cco-clean, cco-tools),
  ecc:context-budget, ecc:token-budget-advisor, ecc:strategic-compact, simplify, ecc:refactor-clean, and the rest of ponytail
  (ponytail:ponytail-audit, ponytail:ponytail-debt, ponytail:ponytail-gain; ponytail ultra level for pushing back on scope).
- Declined by the user (2026-11-11, because installed tools already cover them): Token Inspector, Token Shield, token-usage and the other
  token trackers of the catalog (claude-context-optimizer does this), Deep Refactor (ecc:refactor-clean, simplify and ponytail do this),
  agent-context-kit (START_NEW_CHAT and the memory notes do this).

## State (2026-11-12, sprint 8 under way)
- Release 3.0.0 prepared (WRAPUP W3, 2026-12-12): README.md, docs/USER_GUIDE.md, CITATION.cff, appVersion 3.0.0; the tag v3.0.0 follows the final runAll(true) on main.
- Branch main, public on GitHub (origin https://github.com/shadihz/CLT_Analyzer, MIT license, papers stay local); push only when the user asks. Last full run (after X100 / X98 rigid rail / Nemeth EB, 2026-12-11): runValidation 869, smoke 36, benchmarks 39, runGuiTest 161, all PASS. Run before (after W2b S8c, 2026-12-10): runValidation 854, smoke 36, benchmarks 39 (runAll(false)), runGuiTest 161 (profiled, alone), all PASS. Run before (after W2b S8a): runGuiTest (old) 154, runGuiTestV3 138; after S8b runGuiTestV3 160. Run before (after W2b S7b): runGuiTestV3 108. Run before (after W2b S7a): runGuiTestV3 103. Run before (after W2b S6): runGuiTestV3 94. Run before (after W2b S5b): runGuiTestV3 86. Run before (after W2b S5a): runGuiTestV3 79. Run before (after W2b S4c): runGuiTestV3 67. Run before (after W2b S4b): runGuiTestV3 54 of 55 (GV52 test wording fixed, viewer rows then 10 of 10). Run before (after W2b S4a): runValidation 852, runGuiTestV3 45. Run before (after W2b S3): runGuiTestV3 31. Run before (after W2b S2): runValidation 846, runGuiTestV3 22. Run before (after W2b S1): runValidation 843, runGuiTestV3 14. Run before (after WRAPUP W1): runGuiTest 154. Run before (after X89): runValidation 842, runGuiTest 148. Run before (after X86): runValidation 838, runGuiTest 147. Run before (after X85): runValidation 832, runGuiTest 146. Run before (after X83): runValidation 826, runGuiTest 145. Run before (after X84): runValidation 825. Run before (after X80): runValidation 818. Run before (after X79): runValidation 814, runGuiTest 144. Run before (after X44): runValidation 804, runGuiTest 143. Run before (after X74): runValidation 794, runGuiTest 142. Run before (after X43): runValidation 793, runGuiTest 141. Run before (after X78 / X42): runValidation 784, runGuiTest 140. Run before (after X77 stage B): runValidation 783. Run before (after X77 stage A): runValidation 779. Run before (after X28c): runValidation 772. Run before (after X28b): runValidation 768. Run before (after X32a): runValidation 765, runGuiTest 140. Run before (after X40): runValidation 755, runGuiTest 139. Run before (after X71a, runAll(false)): runValidation 755, smoke 36, benchmarks 39. Run before (after X73): runGuiTest 132. Run before (after X72): runValidation 754. Run before (after X29): runValidation 745. Run before (after X26): runValidation 734, runGuiTest 131. Run before (after X28): runValidation 725. Run before (after X25): runValidation 713. Run before (after X69): runValidation 700. Run before (after the data audit): runValidation 692, runSmokeTest 36,
  runBenchmarks 39 (runAll(false)); runGuiTest 127 after X56 (no GUI code changed since): all PASS.
  Run before (after X70 stage E, with the GUI test): runValidation 653, runSmokeTest 36,
  runBenchmarks 39, runGuiTest 124: all PASS. Run before (after X67; GUI test run separately):
  runValidation 647, runSmokeTest 36, runBenchmarks 39, dependency check 459 files, runGuiTest 124: all PASS.
- Sprint 8 so far (docs/CHANGELOG.md): X54 MITC3+ triangle (m.plus = true, solver level), X15 partly (core/edgeDelamOnset, O'Brien's
  energy criterion; [0/+-45/90_3]s still 22 % low), Wang-Crossman rows AW17-AW20, Reddy 1983 rows AX11-AX14 (X18 closed for the code).
- X1 done at solver level: stage A (failure/puckIFF, failure/puckDamage, rows AK20-AK27: +-55 internal-pressure tubes 66 -> 23 %;
  external-pressure tubes worse, 21 -> 27 %) and stage B (failure/inSituStrength, opt.insitu, rows AK28-AK35: first crack of the (0/90)
  coupon 43 -> 123 MPa against 117.5; final failure not improved with Puck).
- X56 partly: Puck p+ / p- are material properties (schema columns 29, 30) and the laminate report / GUI report tab show the Puck block
  (rows AK36-AK40, G1c); open: Puck as a selectable criterion in the failure table, envelopes and plate; in-situ strengths in the report.
- X49 done at solver level: plate/plateEigQ (frequencies and buckling on 4-node, 9-node and triangle meshes, rows BM1-BM10); in the GUI since X58.
- X52 done at solver level: plate/plateSPR and plate/plateErrorQ (patch recovery and error estimate on general meshes, rows BN1-BN6).
- X51 done: free outline on a triangle mesh in the GUI (plateSolveTri, plateTriOutlineMesh; rows BO1-BO5, G101-G105).
- X58 done: natural frequencies and buckling on the free outline, the four-sided plate and the exact hole mesh (plate/private/quadRun
  behind plateSolveTri / plateSolveSkew / plateSolveHole; GUI: plateRun, eigFaces, eigDraw), convergence study on the free outline
  (plateHoleConvergence with P.triOn), plateSPR values in the 3D field maps, the probe and the path plot (the 2D map keeps element
  values); rows BP1-BP8 (Leissa 1973 within 0.12 %), G106-G110.
- X59 done: transient response on the general meshes (plate/private/quadTransient), V-notches on the free outline
  (plate/private/notchIntoOutline), smoothed values in the 2D map of general meshes, click-to-draw vertices (click mode 6); rows
  BQ1-BQ7 (Lam, Hung, Chow 1989 Table 4; Peterson Charts 2.4 / 2.7), G111-G114.
- X7 / X53 done: error-target mesh on the free outline (size field of plateTriMesh, Zienkiewicz-Zhu 1987 rule), the four-sided
  plate (graded parameter lines) and the exact hole mesh (plate/plateMeshAdaptQ, one loop with plateMeshAdapt: private adaptLoop);
  plateErrorQ integrates the error exactly; rows BR1-BR8 (ZZ 1992 L-shape: effectivity 0.987), G115-G117.
- X61 done: transverse shear and the nine-node element in plateErrorQ, point supports on adapted meshes; rows BS1-BS8 (ZZ 1989
  plate checks, Arnold-Falk layer), G118.
- X50 done: large deflection on nine-node meshes, mid-side nodes on the hole circle; rows BT1-BT5 (Levy 1942, exact strip), G119.
- X60 done: large-deflection transient, V-notches on inclined outline edges, New outline / drag / self-crossing refusal, measured and
  published frequencies (rows BU1-BU11, G120-G122).
- X62 done: corner exponents and ZZ 1989 Figs. 5-7 (rows BV0-BV5), Auto scenario on the general meshes (plateScenarioQ, G123),
  point supports in the adapted four-sided plate (stPoints).
- X64 done: Lam 1989 Table 5 (BW1, against the measured frequencies), reactions of a large-deflection transient from fint (BW3), collinear
  outline edges (BW4); Table 3 needs Nagaya 1981 Part II (not supplied). huang1995_rhombic_plates.pdf (the rhombic paper) arrived.
- X65 done: BW2 (Nagaya Part II, clamped against Irie), BX1-BX3 (Huang 60 / 75 deg, corner attractors, inverse corner map), BX5 (radial
  grading), BX6 (Chia 1980 period ratio), BX8 (rigid-mode filter modalKeep). No paper wanted now.
- X63 done: large deflection on triangle meshes (BY1-BY5, G124; triPre: centroid von Karman terms plus a constant element matrix);
  Q8 dropped.
- X67 done: fixes of the independent check (Chamis Tgw in deg F, round-off stress in failCalc, makeLaminate checks; rows CS1-CS6;
  golden smoke values of E13 E21 E22 E23 E30 re-recorded). X68 (library sources, F4) and X69 (results-table traceability) wait
  for the user.
- X66 done: corner attractors only at singular corners (Burton-Sinclair cornerLambda), inclined clamped edges in the grid advisor, Chia
  and Sathyamoorthy 1980 Fig. 8 (BZ2-BZ4); BZ1 and BZ5 left out (ROADMAP X70). Ali and Atwal 1980 arrived (free cutouts).
- X70 stage E done: held and free central openings (BZ5 Pal 2020, BZ6 clamped, BZ7 Zhang 2018 bracket and Liew 2003); the free 0.5a S-A
  mode and Nagaya's ring plate stay open (ROADMAP X70).
- X56 done with the in-situ half of X57: Puck = ply criterion 7 everywhere, in-situ strengths (H.insitu, GUI check box), library
  beta / in-situ columns (DA rows, G125-G126); DA3 and DA7 left in X57.
- Data audit applied (2026-11-16): wwfe2002_lamina.csv set T fixed (34 rows), group DV (32 transcription rows), note corrections.
  DA7 settled: Puck-Schuermann 2002 Fig. 10 was drawn with other parameters (puckIFF confirmed independently).
- X68 done: WWFE-I AS4/3501-6 row, typical rows marked unsourced (DB1-DB3, G127). X69 done: evidence / restated columns from
  validation/traceability.csv (DC1-DC4; a new row needs a line there). Graphify review: ROADMAP X71.
- X25 done: Monte Carlo of the plate (study/plateMonteCarlo, rows DD1-DD11, G129), failCalc vectorised. NEXT: the user chooses
  (X28 in progress, see below).
- X28 done (2026-11-17): FORM / SORM (study/formSorm, study/reliability; rows DE1-DE10, G130), Hashin strength-ratio jump fixed
  (branchEntry; rows FV1, FV2), mutateRun skips while loops.
- X26 done (2026-11-17): pooled CMH-17 basis values (study/basisPooled, basisAnova; rows DF1-DF9, G131).
- X29 done (2026-11-17): design of experiments and response surfaces (study/doeDesign, rsFit, doeStudy; rows DG1-DG11, G132). All
  HIGH PRIORITY rows are done. X26 levers run: dryer clean, mutation survivors in ROADMAP X72.
- X72 done (2026-11-18): checks that kill the X26 mutation survivors (rows DH1-DH9; 194 of 200 killed, 6 equivalent).
- X73 done (2026-11-18): basisValues 17 -> 6 (row DI1). Open user decision: X74 (Hanson-Koopmans with ties at the bottom). DF3 readings recorded
  in benchmarks/cmh17pool.source.txt (none reproduces CMH17-STAT).
- X71(a) done (2026-11-18): runValidation.m is a 24-line runner; each group is validation/private/v_<name>.m, with fixture.m, rec.m
  and the shared helpers beside them (plan X71a).
- X40 done (2026-11-18): no function of CLT_Laminate_Analyzer above 9 (plan X40); proof by guiSnap_ logs of runGuiTest (see the plan's
  outcome for the masks and the two-window caveat).
- X32(a) done (2026-11-18): shear Nxy in the layup buckling search (study/galerkinBuckling, Galerkin series of the simply supported
  plate; Jing / Liu strip model as opt.shearModel = 'strip'; rows DJ1-DJ10, G140; benchmarks/shearbuckling.source.txt). New open rows:
  X75 (mutation survivors in older optimiser code); X32 rest (FE model in the search, D16 / D26, thick laminates).
- X28(b) done (2026-11-19): group DK (Kam et al. 1996; rows DK1, DK2, DK6, benchmarks/kam1996.source.txt, all three restated after the
  first run and disclosed). DK3-DK5 (nonlinear loads 4-18 % below Kam, patch loads 22-47 % below the experiments) dropped by the user:
  ROADMAP X76. No product code changed.
- X28(c) done (2026-11-19): group DL (Lin 2000; rows DL1, DL2, DL4, DL6, benchmarks/lin2000.source.txt; plate size 100 mm from Kam, Lai,
  Liao 1996). Reliabilities against Lin's beta method and the measured COV dropped by the user: ROADMAP X77 (our COV 4-9 % above Lin's).
  No product code changed. Papers for the gap work all supplied (Reddy and Pandey 1987, Kam and Chang 1992 / 1993, Reddy and Reddy 1992,
  Engelstad and Reddy 1993); Kam and Lin 1992 Proc. NSC and Lin's thesis are not obtainable (do not ask again).
- X77 stage A done (2026-11-19): plate/plateFailurePoints (nine-node Gauss points / nodes), group DM (Kam nonlinear within 1.7 % on his
  idealisation, Reddy and Reddy 1992 within 1.2 %); Reddy and Pandey 1987 not consistent with Reddy and Reddy 1992 (dropped); ROADMAP X78.
- X77 stage B done (2026-11-19): transverse shear tau13, tau23 in the criteria (F.tshear on the plateFailurePoints path; tau23 against
  ILSS, tau13 against S), group DN. It does NOT close the 5-9 % Tsai-Wu gap to Kam / Reddy (cause unknown; X77 open); with it our COV
  matches Lin's measured scatter (DN7).
- X78 and X42 done (2026-11-19): plate/private/edofU at all 13 readers of element displacements (1 x 1 meshes work, row DO1);
  backslash instead of inv in plateQuadB and plateErrorIndicator (private cornerEnergy).
- X43 done (2026-11-19, plan X43): nonlinear in-plane shear together with large deflection on the rectangular mesh (consistent tangent, group DP, G141).
  The published check (Hu 1995 Fig. 5, compression postbuckling) needs an initial-imperfection input: ROADMAP X79 (user decision).
- X74 done (2026-11-19, user decision): Hanson-Koopmans ties stay NaN and the result says why (R.nonpar.note, CMH-17-1H 8.3.6.6.4.2; DQ1, G142).
- X44 done (2026-11-19, plan X44): nonlinear in-plane shear (option 7) on the general meshes of plateSolveQ (4-node, nine-node, MITC3, MITC3+;
  linear secant fixed point and large deflection with the consistent tangent; MITC3+ refused with large deflection), group DR, G143; plateNLSolve
  clears lastwarn when it bisects (found by DR5). Left: ROADMAP X80 (large deflection on inclined edges), X81 (Gauss-point ratios), X82 (MITC3+).
- X79 done (2026-11-21, plan X79): initial geometric imperfection (P.nlin.imp = max |w0| of the lowest buckling mode) in every large-deflection path,
  GUI field 'imperfection w0', group DS, G144; Hu 1995 Figs. 3-5 within 2-5 % after the restatement of DS6-DS8 (user decision). Gaps: ROADMAP X83.
- X80 done (2026-11-21, plan X80): large deflection with constraints on inclined edges (edge frames in the large-deflection solve), group DT, G145.
  The Hu, Yang, Lin 2006 rows (DT6 / DT7) were dropped after the first run (user decision): ROADMAP X84 (load / displacement definitions).
- X84 done (2026-11-21, plan X84): group DU, Hu, Yang, Lin 2006 skew plates. Hu's N per unit plate height and u = mean edge displacement
  confirmed on held-out figures (other readings miss); DU1 restated to the skew-90 ratio (absolute up to +9.9 %, same bias at skew 90:
  ROADMAP X85); four Fig. 5 readings that sat on the failure curve redigitised (two after the first run, user decision). No product code.
- X83 done (2026-11-21, plan X83): stage A diagnosis (benchmarks/x83.source.txt: Fig. 5 softening = Green-Lagrange membrane strain, within
  1.4 %; Fig. 4 nonlinear-shear gap mesh-independent, no numerical cause); B1b built: large-deflection results warn above 2 % membrane
  strain (nlStrainWarn, group DW). Green-Lagrange kinematics: ROADMAP X86.
- X85 done (2026-11-22, plan X85): the +5-10 % to Hu, Yang, Lin 2006 is the transverse-shear stiffness (our FE = Navier FSDT, DX1); Hu's values
  follow ABAQUS's computed stiffness (Theory Guide 3.6.8), not his eq. 4 (0.83). New shearStiffness(R,L,'abaqus') and GUI list "transverse shear";
  group DX (Hu-Tzeng 2000 held out, own 3-D monoclinic strip solution: the ABAQUS rule is within 1.5 % of 3-D for angle plies at S = 10,
  5/6 and our equilibrium 4-5 % off); DU1 absolute again with that rule (DU8 = ratio). Left: X87, X88, X89 (default shear rule).
- X86 done (2026-11-22, plan X86): finite membrane strain as the option P.nlin.green (GUI check box), group DY: exact SVK strip, Hu 1995 Fig. 5
  within 0.3 %, option off bit for bit; Fig. 4 postbuckling with finite strain has a limit point (ROADMAP X90).
- X89 done (2026-11-26, plan X89): no shear rule wins everywhere against 3-D (Pagano 1970 confirms our 3-D strip); 5/6 stays the default,
  the GUI tooltip and accuracy report advise ABAQUS rule for pure +-theta laminates, equilibrium otherwise (group DZ).
- NEXT (user decision 2026-11-29): wrap-up, docs/plans/WRAPUP.md. W1 (stabilise) DONE 2026-11-29: no refusal escapes, static sweep clean, X90 note. W2a (design) DONE and approved 2026-11-29 (canvas https://claude.ai/artifact/TAmY3ABy7U8EqYmtcDMEAZ). W2b S1 DONE 2026-11-29: CLT_Laminate_Analyzer('v3') opens the workflow GUI (module gui/: shell, model struct, step 1 + material library window, Results > Laminate; report text identical to the old GUI for all 32 presets, runGuiTestV3 GV1-GV14). W2b S2 DONE 2026-12-02: step 2 loads & environment, per-material k3 / D3 / Mm in the material form (m.matHyg), folded Advanced block; two k3 solver bugs fixed (row k3 in cltAnalyze, per-ply paths: rows AU5-AU7). W2b S3 DONE 2026-12-02: page 3 Analysis > Laminate options (criterion, F12*, in-situ, nonlinear shear, free-edge width, folded mechanisms), Fit shear law in the material library window, Results > Laminate > Free edge with the edge delamination onset (core/freeEdgeDelam, X55 GUI part; rows AW21-AW26, GV23-GV31). W2b S4a DONE 2026-12-02: Analysis > Plate inputs, solve and report (m.plate, modelPlateInput / modelPlateSolve / modelPlateText; plate text identical to the old GUI in 19 scenarios, GV32-GV45). W2b S4b DONE 2026-12-02: plate result viewer (field maps, 3-D views, path, query, animation) with the user's real-thickness report fixed (V1 camera, V2 cut position, V3-V5) and two solver bugs fixed (M1 spring modes in plateEigQ, BP9; H1 cross-ply smoothing rule in the viewer). W2b S4c DONE 2026-12-05: click-to-place on the plate preview (supports, point loads, outline vertices, New outline; pure gui/private/plateClick) and probe / query by click on the field map (probe text identical to the old GUI; grid path plot of nodal fields fixed; GV56-GV67). S4 (the plate) is complete. W2b S5a DONE 2026-12-05: Analysis > Studies question-first (sweep, sensitivity, design of experiments, basis values; pure gui/modelStudy; study dropped on input changes; table identical to the old GUI in 16 scenarios; GV68-GV79); plan "S5 plan" in docs/plans/W2b.md (batch run moved to S7). W2b S5b DONE 2026-12-05: Monte Carlo and FORM / SORM of the laminate and the solved plate, correlations, random inputs from material SD, progress dialog (GV80-GV86); S5 complete. W2b S6 DONE 2026-12-09: Analysis > Layup optimisation and its Results page (pure gui/modelLayupOpt; kept across a layers change, dropped when its inputs change; GV87-GV94). W2b S7a DONE 2026-12-09: File > Open model / Save model in the old model-file format (modelImportOld for every part, modelExportOld, reproducibility check; same input hash in both GUIs; GV95-GV103); plan "S7 plan" in docs/plans/W2b.md. W2b S7b DONE 2026-12-09: Export report, Export materials (CSV), Batch run (pure gui/modelBatch, table on Results > Studies), Maximise window, Plate guide (GV104-GV108); S7 complete. W2b S8 plan approved 2026-12-09 (docs/plans/W2b.md "S8 plan": golden texts, GV numbers tagged with G ids, split S8a / S8b / S8c). S8a DONE 2026-12-09: the old GUI side of every identity row is a golden file in validation/golden/gui (runGuiTestV3(verbose,'record') records it), 30 more ports GV109-GV138, library-window import bug fixed (libList). S8b DONE 2026-12-10: 22 plate-solve ports GV139-GV160 (G141 added), RED by disconnected inputs (appdata cltGuiTestRed), ROADMAP X94, X95. S8c DONE 2026-12-10: the workflow GUI is the only GUI (launcher, v2 GUI and its test deleted, runGuiTest = the former runGuiTestV3 with GV161 traceability), W2b complete. Case studies for the presentation in case_studies/ (README) and docs/presentation/. NEXT: W3 release v3.0; open: ROADMAP X96 (rigid edge displacement, branch x96-rigid-edge has its first test group), X97, then W3 release v3.0. Plan X90 is written (docs/plans/X90.md; Hu 1993 arrived for it). Open: X90, X91 (arc-length), X92 (3-D-matched shear
  factors), X87, X88, X81, X82, X77 Tsai-Wu gap, X76, X75.
  billion-context installed 2026-11-12 (bili CLI in ~/.local,
  ANTHROPIC_BASE_URL to the local proxy, DISABLE_AUTO_COMPACT=1; /acp-cache shows its stats); undo: remove those two env keys.
- Open rows: X2-X63 (X1, X7, X27, X49, X50, X51, X52, X53, X54, X58, X59, X61 done; X15, X56 partly). Next: X60, X62.
  Not obtained: Williams 1952 (ROADMAP 'Papers to obtain').
- docs/reviews/2026-11-05-ub-mode-review.md: all ten findings fixed (outcome table at the end).

## Workflow the user asked for (every roadmap step)
1. ub-mode skill (~/.claude/skills/ub-mode): plan with ecc:plan and WAIT for the user's go-ahead; tests first (a row that fails for the
   right reason, then the code); levers; small commits saying Why / What / Proved; an action log in the final report.
2. Every plan lists helpful papers with DOI and asks the user for them (they put them in validation/benchmarks/sources/).
3. Never invent material data; skipped or unfinished parts go into ROADMAP "Future possibilities" (X rows).
4. No commit attribution lines; push only when the user asks.
5. Levers: CRAP (validation/crapReport.m, profiled runAll, gate: every new or touched function complexity <= 9), duplication
   (devtools/dryer.py: no function pair >= 0.8), mutation (validation/mutateRun.m against a fast group script that sets allPass;
   it edits the source temporarily: never commit while it runs), pkgtool (devtools/pkgtool.py check: layering
   materials < core < failure < plate < gui_helpers / GUI; no local functions outside validation, helpers go in private/).
   Run pkgtool with: "/c/Program Files/Calibre2/calibre-debug.exe" -e devtools/pkgtool.py -- check  (modules: regenerates docs/MODULES.md)

## Proof tools for refactors (devtools/pin, devtools/extract.py)
- pinRec_.m: put `pinRec_('name',nargout,nargin,{'arg1',...}); % PINTEMP` as line 2 of a function, set CLT_PIN to a folder, run the
  tests: the inputs (with nargout and rng state) are saved, deduplicated. replayPins(dir,'ref'|'cmp') replays them before and after a
  change and compares with isequaln (firstDiff names the first difference). Remove the hooks (sed '/% PINTEMP$/d') before committing.
- guiLog_.m: append `guiLog_('tag',cellText); %GUITEMP` to a GUI line and set CLT_GUILOG to log texts during runGuiTest (GUI functions
  cannot be replayed); diff the logs before / after with solve times masked.
- extract.py: moves line ranges of a MATLAB file word for word into new nested functions (spec JSON, see the header).
- runValidation(verbose,{'BI','BJ'}) runs single groups (seconds to minutes); group BI is validation/private/v_BI.m (X71a).
- Comparing two full runValidation tables: the Note of DD5 holds measured times and differs between runs; mask it (X71a).

## Practical notes
- Long MATLAB runs: powershell -NoProfile -ExecutionPolicy Bypass -File devtools/runBatch.ps1 -Script <script.m> -Log <log> in the
  background, then read the log; MCP MATLAB calls time out. Plain `matlab -batch` idles 12-25 min (and more) at shutdown after a full
  runValidation, with no CPU use, even with quit force (2026-11-13): runBatch stops the run 15 s after its end marker (ALL CHECKS
  PASSED, SOME CHECKS FAILED or END OF SCRIPT). A runAll in the MATLAB desktop is not affected (it just returns).
- A GateGuard hook asks for facts before the first edit of a file (callers, purpose, user's words) and before the first Bash command:
  state them, then retry.
- Bash heredocs break on MATLAB transposes ('): write files with the Write tool.
- GUI: module gui/ (plan W2b): guiShell, one model struct per window (appdata 'model'), pure model functions (modelLaminate, modelPlateInput / modelPlateSolve, modelStudy, modelLayupOpt); runGuiTest drives it by Tag; golden texts of the old v2 GUI in validation/golden/gui (runGuiTest(false,'record') re-records after an intended text change).
- PDF text: pdftotext -layout; scanned books: "/c/Program Files/Calibre2/app/bin/pdftoppm.exe" -r 75 -gray -f P -l P -png, then read
  the image.
- Never put a % comment into the middle of a MATLAB line with sed: everything after it is commented out (X59, row BQ3).
- pkgtool reads a transpose (P.map(:)') followed by a quoted string on the same line as one string: keep them on separate lines (X53).
- GateGuard may refuse one edit of a parallel batch while the others go through: check every result before running the tests (X53).
- Mutation with a whole group can take hours: a scratch script that mirrors the relevant rows and sets allPass runs in seconds (X61).
- mutateRun in a batch MATLAB: run() switches to the test script's folder, so a scratch script must find runValidation on the path
  (addpath the validation folder in the driver); mutateRun now refuses when the script fails on the unmutated source (X29: without it
  every mutant was "killed" in 0 s). Long mutation loops through the MCP tool time out and can restart its MATLAB mid-mutant: check
  git status for a left-over mutant (X29: pooledK.m), and run long loops with runBatch.
- mutateRun: a survivor can be an equivalent mutant (a term multiplied by zero in every test geometry); check one by hand before
  blaming the tool.
- Calibre's Python (calibre-debug) runs with asserts switched off: a patch script must check with `if ...: raise SystemExit(...)`,
  not with assert (found in X58: a replacement that matched twice went through).
- The Read tool cannot render PDF pages here (pdftoppm not on PATH); text of a born-digital PDF: "/c/Program Files/Calibre2/ebook-convert.exe" in.pdf out.txt.
- Group runners for a single group: runValidation(false,{'BK'}) in a small script run with matlab -batch (the scratch scripts of a chat are lost).
- Write the scratch script BEFORE starting runBatch on it (W2b S8a: twice a run started on a missing file and ended at once). A sed
  rename with a greedy (.*)); pattern moves the new argument to the last call of a two-statement line: rename calls with the Edit tool.

## Meshes and elements as built (B4 / B5; differs from the first plan, which wanted m.faces and a move of every m.quads reader)
- One mesh struct for plateSolveQ: m.X, m.quads (E x 4 corners: plots, gradients, edge searches, probe), m.nn, m.E, quality fields.
  4-node: no m.type. 9-node (plateQuad9): m.type 'quad9', m.elems (E x 9), m.edges (sub-edges), m.cedges / m.cmid.
  Triangles (plateTriMesh): m.type 'tri3', m.elems (E x 3), m.quads = [elems elems(:,3)] (degenerate), m.edges.
- Dispatch points: plate/private/quadElementType (element routine), plateQuadStrain (recovery), edgeShares (edge loads),
  quadConstraints (m.edges), quadSolve (large deflection: 4-node only), meshOrder (P.order = 9 in plateSolveHole / plateSolveSkew).
- GUI: element order list (4-node / 9-node) for the exact hole / notch mesh and the four-sided outline. Triangles: the free outline (X51).
  Every analysis of the GUI goes through its nested plateRun; element fields on general meshes are smoothed with plateSPR.
- Rows: BL (MITC9, benchmarks/mitc9.source.txt), BK (MITC3 and the mesher, benchmarks/mitc3.source.txt), G93.

## Memory (Claude Code auto-memory, loaded each session)
continuation-rules, record-skipped-work-on-roadmap, ask-for-papers, papers-to-obtain, ub-mode-workflow.
