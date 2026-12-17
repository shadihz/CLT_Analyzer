# Plan DD: checking the double-double claims as Minak did (case study), written 2026-12-17

Goal: use the program to re-check, claim by claim, Minak's validation of Tsai's double-double (DD) laminates ([+-Phi/+-Psi] blocks
repeated, not mirrored) and compare with LamSearch DD. Inputs and printed numbers: docs/presentation/cases/minak_dd.md (slide
numbers there). No published Minak paper found (web search 2026-12-17): the deck is the primary source. Workflow: ub-mode (rows RED
first, levers CRAP <= 9, dryer, mutation, pkgtool). Validation group EG (EA-EF taken; EF claimed by X98 / X102, noted in the shared
notes). No product (solver / GUI) code is planned: every check uses existing modules; the DD-specific helpers live in
validation/private (see decision D1).

## Already settled by a scratch prototype (2026-12-17, Python, not committed)
- Slide 16 reproduced to the printed digits (D11* 33.0-129.4 / 78.2-84.2 / 80.5-82.0 GPa, |B*| 32.1 / 8.0 / 4.0).
- Slide 35 reproduced exactly with DD [+-20/+-66]_n, QI [0/45/-45/90]_ns, D* error = max|D* - A*| / A11*, B* = max|B*| / A11*.
  New finding for the case study: D11* = A11* for every n; the DD "D* error" is all D16*, D26* (bending-twisting), which matters
  for buckling (EG13).

## Checks (one per claim; module; reference; tolerance)
| Row | Claim (slide) | Module | Reference | Tolerance |
|---|---|---|---|---|
| EG1 | Universal invariants (21) | materials + core (Q, U1-U5 of libraryMaterial T300/5208) | Tr 206.5 GPa, U1* 0.370, U5* 0.130, Q11/Tr 0.880 | printed digits |
| EG2 | Trace the same for every layup (22) | core/cltAnalyze, A/h | 5 laminates, A11*, A22*, 2A66*, sum | 0.05 GPa |
| EG3 | One test gives all stiffnesses (24) | cltAnalyze, engineering constants | [+-0/+-60]: 49.7, 29.0, 10.6, 8.6, 47.2 % of Tr; Tsai T700 within 1.5 points | 0.05 points |
| EG4 | A DD for any quad stiffness (11-12, 42) | lamination parameters -> angles (helper ddEquiv), A* of both laminates equal | slide 12 table incl. the two "none"; Tsai's 10 fuselage zones | 0.05 deg (slide 12), 1 deg (slide 42, printed rounded), A* equal 1e-10 |
| EG5 | Stacking order irrelevant after repeats (16) | cltAnalyze over the 24 orders, n = 1, 4, 8 | D11* ranges, max abs B* | 0.05 GPa |
| EG6 | Homogenized without symmetry (35) | cltAnalyze, n = 1..32 | D* error, B* coupling (DD and QI columns) | 0.05 points |
| EG7 | Thin DD warps after cure, until about 32 plies (35) | hygrothermal: cltAnalyze free cool-down curvature; plate FE free square 300 mm on three point supports | qualitative; checks: QI sym kappa = 0; DD twist kappa_xy scales with 1/n^2 (2 %); FE corner warp = CLT kappa_xy a b / 4 (2 %) | as stated |
| EG8 | [+-60] skin shrinks when heated, [+-30] expands (49) | hygrothermal: laminate CTE | sign in the hoop (y) direction, values reported | sign |
| EG9 | Stronger than quad, 7 loads (30-32) | failure: Tsai-Wu F12* -0.5, homogenized (DD as [+-Phi/+-Psi]s: same A, B = 0); helper ddGrid on 2.5 deg grid; every 16-ply quad | best DD [+-27.5/+-60] 2.07, best quad 19/63/19 2.04, QI 1.80 | 0.01 in R |
| EG10 | Where the advantage comes from (33) | as EG9, one load at a time | best DD and DD / quad of the 6 loads | 0.01 (loads 5-6 read as L5, L6) |
| EG11 | LamSearch worked example (manual 8) | as EG9 on 1 deg grid, 5 main + the 44 random cases read from the page; field quad 1 % shares, 10 % rule | [+-0/+-51] R4 0.624; 50/40/10 0.626 | 0.002 |
| EG12 | Lighter than quad (37) | DD: ddGrid + 4-ply rounding; QI 8-ply steps; quad: study/layupOptimise 'minplies' with min10 | DD 0.50 / 1.00 / 2.00 / 3.50 / 7.00 mm; QI 1 / 2 / 3 / 5 / 10 mm (rows); quad column reported only (our optimiser steps 4 plies, Minak's quad 2: 1.25 and 7.75 mm cannot be met) | exact ply counts |
| EG13 | Buckling, homogenized vs real stack (LamSearch: thinnest DD [+-40/+-65], 24 plies, 500 x 150 mm) | study/galerkinBuckling (homogenized D, Nxy) and plate FE buckling of the real [+-40/+-65]6T stack (B, D16, D26 included) | LamSearch 24 plies; FE homogenized (many thin plies) = Galerkin within 1 %; real / homogenized ratio reported as a finding | 1 % |

Case-study results without a published reference (reported, no row beyond the module's own validation):
- Plate buckling with a central hole (plate FE, plateHoleMesh, d = 50 mm, the LamSearch panel): DD 24-ply real stack vs the
  32-ply quad 3/4/1 symmetric, under the control load; with mesh convergence (plateHoleConvergence).
- First-ply failure envelopes in (Nx, Ny) of the best DD, the best quad and QI (failure/failEnvelope), one figure.
- Monte Carlo (study/monteCarlo, 2000 samples): ply angle scatter sd 1 deg and ply thickness CoV 3 %, first-ply load factor of the
  best DD vs the best quad at the EG9 control load: does DD's two-angle freedom make it more or less sensitive?

## Claims this tool cannot test today (and why)
- Ply drops, tapering, card sliding, thickness that follows the load (slides 38-41, 43): no ply drops or variable thickness in the
  laminate or plate model: ROADMAP X33.
- Continuous (Phi, Psi) search inside the layup optimiser: layupOptimise takes discrete 2-ply stacks, symmetric only; the DD grid
  search here is a validation helper (D1): ROADMAP X33 (continuous angles, lamination parameters).
- Unsymmetric DD stacks and bending moments in the optimiser: refused / excluded today: ROADMAP X34.
- Optimisation on the FE plate (holes, other supports, D16 / D26): open part of X32. EG13 / the hole study do it by hand.
- Tsai's omni envelopes and his rating tables (slides 26-27, 31): material T4708/MR and the application loads not given.
- Fatigue, layup speed, test counts, grids, NCF (slides 39, 44-50): experimental.

## Deliverables
1. validation/private/v_EG.m (rows EG1-EG13, RED first: the helpers do not exist), helpers validation/private/ddEquiv.m,
   ddGrid.m, quadGrid.m (each small, CRAP <= 9); the 44 LamSearch random cases as a data block in v_EG (read from the page in
   the built-in browser, with the seed and the page version noted).
2. Case-study model files, written by the program's own File > Save model (kept local, *.mat ignored): dd_minak_cooldown_<n>.mat
   (DD [+-20/+-66]nT, n = 1, 4, 8, free plate with the cure cool-down: Solve shows the warp), dd_lamsearch_24ply.mat and
   dd_lamsearch_24ply_hole.mat (buckling), quad_lamsearch_32ply_hole.mat.
3. case_studies/README.md: section "Double-double (Minak, Tsai)": the claim table with Minak's verdict, ours and the numbers;
   minak_dd.md linked; ROADMAP rows: findings and anything skipped go to "Future possibilities".
4. CHANGELOG, validation count; runAll in the background via devtools/runBatch.ps1 at the end.

## Estimates
- Helpers + v_EG rows EG1-EG10 (pure CLT, failure): about 1.5 h; MATLAB runs of group EG under 1 min each.
- EG11-EG13, hole buckling, Monte Carlo, the .mat files: about 2 h (plate FE runs a few minutes; Monte Carlo 2000 samples < 1 min).
- Levers, README, CHANGELOG: about 1 h. runAll about 30 min in the background. Total about 5 h of session time.

## Decisions for the user
- D1. DD helpers in validation/private only (recommended: no product change; a DD search in the GUI is X33) or a public
  study/ddSearch with a GUI entry now (about 3 h more, GUI rows).
- D2. Cure cool-down for EG7: Delta T = -155 K (177 to 22 C, T300/5208 cure) unless you prefer the library's stress-free
  temperature.

## Helpful papers (please provide the PDFs you can get)
- S. W. Tsai, Double-Double: New Family of Composite Laminates, AIAA Journal 59(11), 4293-4305, 2021, DOI 10.2514/1.J060659
  (DOI to confirm on the PDF).
- E. Kappel, S. W. Tsai, Double-Double laminates: a review on the status quo in the spring of 2024, DOI 10.57965/g2cb-8t21 (open,
  elib.dlr.de/204753).
- E. Kappel, Double-Double laminates for aerospace applications - finding best laminates for given load sets, Composites Part C
  8, 100244, 2022 (open, elib.dlr.de/185945; DOI to confirm).
- Zhao et al., AIAA Journal 2023, DOI 10.2514/1.J062639 (open copy orca.cardiff.ac.uk/157840).
- S. W. Tsai et al., DOUBLE-DOUBLE (e-book, 2nd ed., Stanford 2023, free): Tsai's own tables behind slides 27, 31, 42.

## Outcome (2026-12-17)
Built as planned (D1: helpers in validation/private; D2: 177 -> 22 C). Final row numbers differ from the table above: EG1-EG3
invariants / Trace / percentages, EG4 equivalent DD, EG5 Tsai's fuselage zones (finding), EG6 stacking order, EG7 homogenization,
EG8 D11* = A11*, EG9 cool-down warp (|kappa|, not only kappa_xy), EG10 CTE sign, EG11 seven loads, EG12 single loads, EG13 LamSearch
strength, EG14 slide 37, EG15 LamSearch buckling + FE, EG16 real stack vs homogenized strength (new). The free-plate FE warp check of
the old EG7 was replaced by the CLT 1/n^2 law (the curvature is already exact in CLT; the plate adds nothing for a free laminate).
Results and findings: case_studies/README.md; leftovers: ROADMAP X104.
