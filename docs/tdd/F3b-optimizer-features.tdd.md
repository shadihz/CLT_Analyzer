# TDD evidence: layup optimisation features from the user's LaminateOptimizer.m

Source: the user's stand-alone file LaminateOptimizer.m (reviewed 2026-11-04, not added to the repository). Request: "check this code and add the useful features to layup optimisation".

## Review of LaminateOptimizer.m (findings, not changes to it)
- Sound: Qbar transformation, Tsai-Wu (F12 = -1/2 sqrt(F11 F22)), Tsai-Hill, Hashin 1980 plane stress, strain-to-stress transformation, strain energy, vectorised evaluation, symmetric / balanced encoding, contiguity check over the full laminate.
- Points to know: the 'strength' objective ranks feasible designs by the failure factor closest to the safety factor (not the maximum, although the header says maximum); results with the same objective and failure factor are dropped as duplicates (hides different stacking sequences); the 10 % rule checks only the 0 / 45 / 90 families; above 2e5 designs it switches to a genetic algorithm without proof of optimality; the material list mixes verified (Soden 1998) and 'indicative' values; no buckling.

## Taken over
| Feature | Where | Test |
|---|---|---|
| Stiffness objective (stiffness index, no failure, no buckling), exact | study/layupOptimise | BE1 |
| First-ply factors of max stress, max strain, Tsai-Hill, Tsai-Wu, Hashin; critical ply and mode | layupOptimise (details) | BE2 |
| Ply thickness for factor 1 | layupOptimise (details) | BE3 |
| Allowed angles -> balanced stacks | layupOptimise (opt.angles) | BE4 |
| Critical ply outlined, new table columns, CSV export, angles saved | GUI tab | G74, G75 |

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `94f252a`: no stiffness objective, si, fpfAll, treq, angles; GUI has no angle field or CSV export | | |
| Implementation | | `22b82aa`: runValidation 427 of 427, runSmokeTest 36 of 36, runBenchmarks 39 of 39 (runAll); runGuiTest 81 of 81 (rerun after a test fix: readtable split the layup column on spaces, read with Delimiter ','); checkDependencies and pkgtool passed | below |
| Debug | the per-design thickness bisection made the BD/BE block take 4.5 minutes (400 listed designs in BD2): without the environment the failure factor scales exactly with 1/t, bisection only when the environment is on (34 s); GUI: long objective names pushed the buttons out (fixed-width dropdown, buttons below the table) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Stiffness index 1 for equal 0/+-45/90, Ex / Ex(QI) for 0 deg under Nx; stiffness optimum = full enumeration | BE1 | PASS (4e-16) |
| 2 | All five criteria = Xt h / Nx for 0 deg under Nx; Hashin mode fibre tension | BE2 | PASS (2e-16) |
| 3 | Required thickness = t lambda_b^(-1/3) (buckling), t / lambda_f (failure) | BE3 | PASS |
| 4 | Angle sets build the stacks | BE4 | PASS |
| 5 | GUI columns, critical ply outlined | G74 | PASS |
| 6 | CSV export | G75 | PASS |

## Known gaps
- Moments and unsymmetric / unbalanced layups (which LaminateOptimizer.m allows) are not in the exact search: roadmap X34.
