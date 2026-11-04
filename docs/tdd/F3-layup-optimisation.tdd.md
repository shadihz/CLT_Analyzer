# TDD evidence: roadmap F3, layup optimisation with manufacturing rules

Source plan: the F3 plan confirmed in chat on 2026-11-04, changed at the user's request ("I want it to be able to also prove it's the best"): the genetic algorithm was replaced by an exact branch and bound. Papers supplied: Soremekun et al. 2001, Le Riche and Haftka 1995, Jing et al. 2015, NASA Task 22 (Bailie et al. 1997), CMH-17-3H Vol. 3. Readings: validation/benchmarks/layupopt.source.txt.

## User journey
- As a designer, I want the best stacking sequence for my plate and loads under the usual manufacturing rules, with proof that no better design exists, so that I can trust the layup and the minimum ply count.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Prototype | full enumeration of all 44- and 48-ply designs (Le Riche and Haftka 1995) before any code: no 44-ply design feasible, the paper's 48-ply designs are global optima; Soremekun's 3973.01 reproduced | | basis for BD2, BD3 |
| Tests first | `68af2eb`: layupOptimise undefined; GUI has no optimisation tab | | |
| study/layupOptimise, private compositions, GUI tab, save / load | | `5748828`: runValidation 423 of 423, runSmokeTest 36 of 36, runBenchmarks 39 of 39 (runAll); runGuiTest 79 of 79 (rerun after a test fix: G71 set the dropdown by its label, not its value); checkDependencies and pkgtool passed (165 files) | below |
| Debug | prototype: wrong stack stiffness units and a half-thickness error (found because known feasible designs came out infeasible); tests: cell nesting in setfield, a comment swallowing the FE solve, an unbalanced-stack input that was balanced; GUI: the nested variable gv clashed with a layout handle; the Run button was cut off (screenshot) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Soremekun 2001: 3973.01 proven optimal; their designs reproduce it | BD1 | PASS (4.5e-8; 2,646 nodes) |
| 2 | Le Riche, Haftka 1995 cases 1-3: 48 plies proven minimal, their designs global optima, 3 practical optima for case 2 | BD2 | PASS |
| 3 | ... multiple load case | BD3 | PASS (1.0067) |
| 4 | Branch and bound = full enumeration (3 objectives, all rules) | BD4 | PASS (1.7e-15) |
| 5 | Rule checks on hand-made layups | BD5 | PASS |
| 6 | Closed-form buckling = FE buckling (cross-ply) | BD6 | PASS (within 1 %) |
| 7 | Node limit gives an honest bound; wrong inputs refused | BD7 | PASS |
| 8 | GUI run, table, stacking plot, proof stated | G71 | PASS |
| 9 | Use this layup | G72 | PASS |
| 10 | Settings saved | G73 | PASS |

## Known gaps
- Buckling is the closed form (simply supported, Nx and Ny, D16 / D26 neglected as in the benchmark papers): exact search on the FE plate model and shear buckling (Jing et al. 2015) are X32.
- "Proven" means proven within this model (closed-form buckling, first-ply failure, the chosen stack set and rules).
- Load case 3 of Le Riche and Haftka: 17 designs within 0.1 % of the optimum against their 13 (their half-wave range is not stated); recorded, not tested.
