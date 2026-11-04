# TDD evidence: roadmap F2 stage A, parametric study and sensitivity

Source plan: the F2 plan confirmed in chat on 2026-11-04 (stage A only). No papers needed for stage A (closed-form checks). Papers for stages B and C supplied: CMH-17 Vol. 1 (2022), Natrella 1963, Stephens 1974, NCAMP NCP-RP-2009-028 Rev B.

## User journey
- As a designer, I want to see how a result (stiffness, first-ply and ultimate load) changes when one input changes, and which inputs matter most, so that I can choose the layup and know which material data must be accurate.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `67028c5`: paramStudy undefined (AZ block); GUI has no Run study button / stTarget field | | |
| study/paramStudy, study/sensitivity, study/private/studyCase, module rule, GUI tab Studies, save / load | | `dfc68ea`: runAll ALL CHECKS PASSED (runValidation 397 of 397, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 70 of 70); pkgtool 157 files passed | below |
| Debug | AZ1 first compared Ex in MPa with library moduli in GPa (test units fixed); AZ3 fixture gave one material index for 8 plies (numeric material selector is per ply); screenshot: from / to / points cut off (two rows now), 90 deg plies labelled +-90; G61 / G62 failed in the full GUI run: plot / barh on an axes without hold reset its properties including the Tag (tag set after drawing; found by running the GUI test up to G61 and printing the state) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Angle sweep of one ply = compliance transformation | AZ1 | PASS (8e-17) |
| 2 | 0 deg ply under Nx: first-ply load = Xt h; sensitivity 1 to Xt and thickness, 0 to E2 | AZ2 | PASS (8e-15) |
| 3 | Euler's theorem: sums of sensitivities (Ex in the moduli 1; first-ply load in the moduli 0, strengths 1, thickness 1) | AZ3 | PASS (7e-5) |
| 4 | Angle sweep point = direct analysis | AZ4 | PASS (0) |
| 5 | Temperature sweep point = direct analysis | AZ5 | PASS (0) |
| 6 | Property and load sweeps act on the right input | AZ6 | PASS |
| 7 | Wrong inputs refused | AZ7 | PASS (4 of 4) |
| 8 | GUI sweep plotted and tabulated | G61 | PASS |
| 9 | GUI tornado chart and table | G62 | PASS |
| 10 | CSV export | G63 | PASS |
| 11 | Settings saved with the model | G64 | PASS |

## Known gaps
- One input at a time (two-factor studies and response surfaces: X29); the plate is not part of the studies (Monte Carlo of the plate: X25); sensitivities are finite differences, so a jump of the governing ply between x(1 - delta) and x(1 + delta) gives a mean slope, not a derivative.
