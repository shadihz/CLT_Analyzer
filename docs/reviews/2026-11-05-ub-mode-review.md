# Code base review with ub-mode (2026-11-05)

Scope: all 175 MATLAB files (product code 329 functions, test code 47 functions) at commit `b7e613e`. Method: the ub-mode principles, plus three levers built for this repository because ub-mode's tools (crapper, dryer, mutator) are Clojure/Java:
- `validation/crapReport.m`: CRAP = complexity^2 (1 - coverage)^3 + complexity per function; McCabe complexity from `checkcode -cyc`, coverage = statement lines executed while `runAll` ran under the profiler (all 616 checks passed during that run).
- `devtools/dryer.py`: structural duplication (identifiers and numbers normalised): function pairs with Jaccard >= 0.8 and repeated 6-line blocks.
- `validation/mutateRun.m`: mutation testing of one file against a fast test script (source always restored).

## Numbers
| Measure | Result |
|---|---|
| Product functions with CRAP >= 10 (gate) | 94 of 329 |
| Product functions never executed by the tests | 44 (complexity sum 102), 40 of them GUI callbacks |
| Mean statement coverage of product functions | 82 % |
| Function pairs with similarity >= 0.8 | 29 (most GUI row callbacks) |
| Repeated 6+ line blocks | 17 (some are data tables: false positives) |
| Code Analyzer messages | 108 in 18 files (42 in runValidation, 25 in the GUI, 13 in importMaterialPDF) |
| `%#ok` suppressions | 154 (140 AGROW) |
| Mutation, core/fitShearLaw with rows BH1-BH7 | 25 of 43 mutants killed |

## Findings (most important first)

1. **The material schema lives in about seven places** (ub-mode: one decision in one place; model the domain). The column order of a material (E1 ... cell, K12, n12) is encoded separately in the GUI table (headers, editable flags, formats, widths, `readInputs` column numbers, `addMat` defaults, library column map `[2:23 25:28]`, model-load padding for 20/22/24 columns), `materialLibrary` (row literal + appended columns), `libraryMaterial` (`col(3)` ... `col(26)`), `importMaterialCSV` (property list, unit classes, `v(20)`, `v(24)`), `exportMaterialCSV` (property list, units) and the tests. E8 had to touch eight files to add two columns. Fix: one `materials/materialSchema.m` (name, table header, unit, unit class, default, required, library column) that every place reads; the material struct and table rows built from it.

2. **Nested parsers share loop variables** (ub-mode: do not share state; Code Analyzer FXUP x 11). In `materials/importMaterialPDF.m` the nested functions `ncamp`, `cmh` and `flush` and the top-level code share `k`, `j`, `jj`, `b`. Correct today only because one parser runs per file and finishes before the top-level loops; the next edit can silently corrupt a loop. Fix: make the two parsers private functions that return their records (no shared workspace). Same pattern, by design, in the GUI (nested callbacks share one workspace): that is why every change needs a manual name-clash grep.

3. **The test suite is one 1,480-line function** (ub-mode: sequence work into verifiable units; mutator). `runValidation` keeps every row group in one workspace (42 Code Analyzer messages, manual variable-clash checks for every new block), cannot run one group, and a full run takes 15 minutes plus 13 for the GUI test. That makes mutation testing infeasible beyond single files with hand-extracted test blocks. Fix: one function per row group (`runValidation('BH')`), the full run calling them in order; the golden counts stay the same.

4. **Long multi-job functions dominate CRAP** (ub-mode: CRAP < 10 by splitting). Well tested but very complex: `plateSolve` (complexity 128, CRAP 137), `monteCarlo` (78), GUI `showPlateText` (58) and `refreshPlatePlots` (53), `importMaterialPDF>ncamp` (53) and `>cmh` (42), `resultEvidence` (47), `layupOptimise` (39), `plateRecover` (38), `importMaterialCSV` (37), `classifyLaminate` (33). Poorly tested and complex: GUI `onPlateClick` (23, coverage 32 %), `elemField` (20, 52 %), `plateAccuracyQ` (37, 74 %). Split by job (mesh / assemble / constrain / solve / recover in plateSolve; sampling / evaluation / summary in monteCarlo).

5. **Untested code** (ub-mode: cover the uncovered). 44 functions never run: the GUI row buttons (add / delete / move / mirror layers, add / delete materials, constraints, cutouts, loads), `plotAlongPath`, `matchEdge` via the GUI, `elem2nodeQ`, `plateGuideText`, and `failure/geomLe` (the geometric fibre-length option of the mechanism criterion in the plate is never exercised). Fix: GUI checks that press each button once and check the table; one validation row for the geometric length option.

6. **Duplication** (dryer). Five delete-selected-rows callbacks (`delLayer`, `delC`, `delCutout`, `delPointLoad`, `delQLoad`) and four selection callbacks are the same code with another table: one helper each. `plateAccuracy` / `plateAccuracyQ` share a 12-line block, `plateProbe` / `plateProbeQ` two 6-line blocks, `ssPlateInput` is copied in two test files (0.87), `largeEig` / `smallEig` 0.81, `plateQuadShape` / `shp` 0.82 (check whether one can call the other).

7. **Test gaps shown by mutation** (fitShearLaw, 18 survivors). 5 survivors are real gaps: the input guards (`||` -> `&&` on lines 14, 16, 27, 36) are not tested with non-finite data, a wrong column count, too few points with G free, or data whose best fit has n <= 1. 12 survivors are boundary flips (`>` / `>=`) on continuous measured values that never hit equality (equivalent mutants), 1 is the start value of the iteration (equivalent).

8. **Two small decisions in two places** (one decision in one place). The GUI turns K = 0 into NaN in two places (analysis and studies); the ksi / Msi factor 6.894757 is written in `importMaterialPDF` and in `private/unitFactor`. Help text of `fitShearLaw` names `importMaterialPDF` as a caller, which it is not (the two-point law is written out there because materials may not call core).

9. **Analyzer hygiene** (do not silence the compiler). 5 suppressions no longer needed (MSNU) in the GUI, 6 deprecated `caxis` calls (use `clim`), 15 values assigned but unused, 140 `%#ok<AGROW>` pragmas (most are small loops where preallocation is trivial).

10. **What is in good shape.** Inputs are checked where they enter (GUI `readInputs`, the importers, `monteCarlo`, `fitShearLaw` refuse bad data with identifiers); the numerical core is pure functions; behaviour tests compare with closed forms and published values rather than implementation details; model saving is idempotent (load-save keeps the hash); layering is enforced by `checkDependencies` and `pkgtool`.

## Suggested order of fixes (each a small, verified unit)
1. Finding 2 (shared loop variables): small, removes a latent bug.
2. Finding 3 (split runValidation into groups): the lever for everything after (fast runs, mutation per module).
3. Finding 1 (material schema): the redesign that stops the eight-file edits.
4. Findings 5 and 7 (tests for the uncovered and the surviving mutants), then 6 and 8 (duplication), 4 (CRAP splits) as the code is touched, 9 (hygiene) in one sweep.

## Action log
| # | Action | Reason |
|---|---|---|
| 1 | Asked which skill was new; read ub-mode SKILL.md and README | the request named "the new skill"; no new review skill was on disk |
| 2 | Copied ub-mode to ~/.claude/skills/ub-mode | Claude Code could not load it from the desktop agent folder (Skill: unknown) |
| 3 | Memory note ub-mode-workflow, PROJECT_CONTEXT section 8 item 11 | "integrate ... to our work flow from now on for each step of the road map" |
| 4 | Built validation/crapReport.m, checked against a hand count | ub-mode Build the Lever; crapper is not available for MATLAB |
| 5 | Profiled runAll (all 616 checks passed) and wrote the CRAP table | coverage needs a real test run |
| 6 | Built devtools/dryer.py, checked the top pair by eye | dryer is not available for MATLAB |
| 7 | Built validation/mutateRun.m; ran it on core/fitShearLaw.m with rows BH1-BH7; source restored (git status clean) | mutator is not available; the full suite is too slow for mutation |
| 8 | Code Analyzer over all files; grep of schema encodings and constants; caller check of never-run functions | principles review |
| 9 | Commit b7e613e (levers, protocol) | small commits, each saying why / what / how proved |

## Outcome (2026-11-09): all ten findings fixed
| Finding | Fix | Proof |
|---|---|---|
| 1 material schema | materials/materialSchema.m read by every consumer (699edff) | outputs of the importers identical to pins; BJ1 |
| 2 shared loop variables | parsers as private functions (d9c8e72) | NCAMP / CMH-17 imports identical to pins |
| 3 one-function test suite | runValidation groups with explicit fixtures (208ffd7) | table identical to the pin |
| 4 long multi-job functions | every function above complexity 20 split, touched functions <= 9 (c91a7dc ... 901b658) | 361 recorded calls replayed identical; GUI texts identical; runAll |
| 5 untested code | G85-G90, BJ2, BJ4-BJ6 (9920398 and the final commit) | runAll 459 + 36 + 39 + 96 |
| 6 duplication | one helper per job (33d994b) | dryer: 0 pairs >= 0.8 |
| 7 mutation gaps | BH9 guards (9920398) | fitShearLaw and helpers: 30 of 44 killed, survivors equivalent |
| 8 decisions in two places | shearLaws helper, unitFactor, help texts (699edff, 9920398) | review of the call sites |
| 9 analyzer hygiene | 0 messages in product code; Kevlar category bug fixed (2e6029b, c50dae4, 901b658) | checkcode; BJ3 red before, green after |
| 10 good shape | kept | layering and pkgtool pass |

| Measure | Review | After |
|---|---|---|
| Product functions with CRAP >= 10 | 94 of 329 | 60 of 538 |
| Never executed by the tests | 44 | 10 (then 6 of them covered by BJ4-BJ6, G90) |
| Mean statement coverage | 82 % | 94 % |
| Function pairs with similarity >= 0.8 | 29 | 0 |
| Code Analyzer messages (product code) | 108 | 0 |
| `%#ok` suppressions | 154 | 117 (109 AGROW in report-line and small loops: ROADMAP X41) |

Left for later (ROADMAP Future possibilities): X40 GUI functions at complexity 10 to 18 not touched; X41 AGROW loops; X42 inv(A)*b kept with a stated reason.

### Action log of the fixes
| # | Action | Reason |
|---|---|---|
| 10 | Pinned importer and validation outputs before each refactor; compared with isequaln after | behaviour must not change in a refactor |
| 11 | Recorded the inputs of every split function during the test runs (pinRec_, temporary) and replayed them before / after | proof stronger than the pass / fail table |
| 12 | Logged the GUI texts during runGuiTest before and after the GUI split (temporary hooks, removed) | GUI functions cannot be replayed in isolation |
| 13 | Ran the old and new layup rule checks (20000 random cases) and classifyLaminate (3000 layups) side by side | the rewrites changed form, not results |
| 14 | Fixed a G89 test that cleared the constraints before solving; fixed my own BJ3 slip (reused label name) caught by the category count | tests first, then the code |
| 15 | Profiled runAll for the CRAP table; covered the helpers it showed as never run | ub-mode: cover the uncovered |
