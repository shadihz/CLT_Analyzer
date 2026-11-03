# TDD evidence: roadmap E5 stage A, steady temperature gradient through the thickness

Source plan: the E5 plan confirmed in chat on 2026-11-03 (stage A). Test runner: MATLAB R2025b; runAll.

## User journey
- As a designer of a hot-side / cold-side panel, I want the temperature to vary through the thickness, so that the thermal stresses and the warpage include the gradient.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `f6c5c01`: AU2 no curvature, AU3 no H.Tz; GUI stops in setEd (no envDTz). AU1 passed (guard) | | |
| applyEnv, cltAnalyze, plateRecover, GUI fields, report line, save / load | | `beb38bc`: runAll all passed (354, 36, 39, 57) | below |
| Debug | AU4 left 2e-6 stress: the plate stabilisation springs resist the free expansion (6e-11 without them); a sed edit had turned the next statement into a comment; the GUI k3 field was first read with str2num (evaluates text), now parsed | `beb38bc` | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | No gradient: identical to the uniform temperature | AU1 | PASS (0) |
| 2 | Free isotropic plate, linear gradient: curvature alpha dT / h, no stress | AU2 | PASS (2e-16) |
| 3 | Two materials in series: interface temperature from t/k3 | AU3 | PASS |
| 4 | Plate on three points: bends freely, no ply stress | AU4 | PASS (6e-11; w 3.59 mm) |
| 5 | GUI: gradient line in the report | G50 | PASS |
| 6 | Gradient and k3 saved with the model | G51 | PASS |

## Known gaps
- Steady state only; no transient heat conduction.
- Degradation at the hottest face for every ply (conservative).
- k3 is user input (no library values): NOT VALIDATED material data.
