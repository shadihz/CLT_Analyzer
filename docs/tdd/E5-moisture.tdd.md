# TDD evidence: roadmap E5 stage B, transient moisture diffusion through the thickness

Source plan: the E5 plan confirmed in chat on 2026-11-03 (stage B); data and exact solutions from the paper the user supplied: Shen, Springer, J. Compos. Mater. 10 (1976) 2-20.

## User journey
- As a designer of a panel exposed to humid air, I want the moisture profile after a given time, so that the residual stresses and the degradation follow the real moisture, not a uniform guess.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `5776164`: Undefined function 'fickSolve'; GUI stops at line 17 (no envMoist) | | |
| fickSolve, moistureData, profile in cltAnalyze / applyEnv, GUI inputs, report, save / load | | `6975b15`: runAll all passed (363, 36, 39, 59) | below |
| Debug | AV5 / AV6 first compared the solver with the paper's worked numbers, which come from its approximate Eq. 4 (the paper says so): the tests now check Eq. 4 with the stored data against the printed numbers, and the solver against the exact Eq. 19 | `6975b15` | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Profile against the exact solution (Eq. 17), D t/h^2 = 0.02, 0.1, 0.5 | AV1 | PASS (8e-5 of Mm) |
| 2 | Weight gain against Eq. 19 | AV2 | PASS (5e-5) |
| 3 | One wet face = s = 2h | AV3 | PASS |
| 4 | T300/1034 data: Mm 1.13 percent, D 2.6e-7 at 350 K | AV4 | PASS |
| 5 | Example 1: Eq. 4 gives 7.6e7 s, solver = exact 8.18e7 s | AV5 | PASS (0.5 percent) |
| 6 | Example 2: Eq. 4 gives 0.97 percent, solver = exact 0.944 | AV6 | PASS |
| 7 | Two layers saturated: weight average of Mm | AV7 | PASS (5e-10) |
| 8 | Uniform profile = uniform moisture in CLT | AV8 | PASS (0) |
| 9 | Free isotropic plate, linear moisture: curvature beta dM / h, no stress | AV9 | PASS (3e-16) |
| 10 | GUI: diffusion line in the report | G52 | PASS |
| 11 | Diffusion settings saved | G53 | PASS |

## Known gaps
- Plots added afterwards (`c7b1ea4`, G54): moisture profile and uptake on the Temperature & humidity tab.
- Published data for T300/Fiberite 1034 only; other materials need D3 and Mm typed in (NOT VALIDATED material data).
- Constant temperature and humidity during the exposure; Mi uniform; no immersion option (Mm = 1.8 percent in water could be typed).
