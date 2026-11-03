# TDD evidence: roadmap D5 stage 2, refined zigzag (RZT) plate element

Source plan: the D5 stage 2 plan confirmed in chat on 2026-11-03 (no plan file). Test runner: MATLAB R2025b, runValidation rows AR1-AR10; runAll for everything.

## User journey
- As a designer of thick sandwich and laminate plates, I want plate results within the accuracy targets where first-order shear theory misses them.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `6e835d5`: Undefined function 'rztStiffness' | | |
| rztStiffness, rztElemStiff, psi block in plateSolve, zigzag term in plateRecover and plateSolid, refusals | | `adfb72f`: AR1-AR10 pass on the first run; runAll all passed (338, 36, 39, 49), no warnings | see below |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Element w = closed-form RZT (sandwich a/h = 10, 40 x 40) | AR1 | PASS (0.11 percent) |
| 2 | Top-face sxx = closed-form RZT | AR2 | PASS (0.14 percent) |
| 3 | Sandwich w a/h = 4 against 3-D elasticity | AR3 | PASS (0.72 percent; FSDT 3.4) |
| 4 | Sandwich sxx a/h = 10 against 3-D elasticity | AR4 | PASS (0.44 percent; FSDT 14) |
| 5 | Thin sandwich a/h = 100, no locking | AR5 | PASS (0.05 percent) |
| 6 | One material: RZT = FSDT with shear factor 1 | AR6 | PASS (2e-13) |
| 7 | Clamped holds both psi, simple support only the tangential one | AR7 | PASS |
| 8 | Membrane patch test on a graded mesh | AR8 | PASS (4e-15) |
| 9 | Core shear stress a/h = 10 against 3-D elasticity | AR9 | PASS (1.0 percent) |
| 10 | Modal, large deflection, exact mesh refused with plateSolve:theory | AR10 | PASS |

Drawing check: plateSolid at the edge x = 0 of the a/h = 10 sandwich: the drawn x-displacement changes by -0.66e-6 per mm through a face and -0.19e-6 per mm through the core (the zigzag kink; FSDT would be one straight line).

## Known gaps
- Not selectable in the GUI yet (stage 3).
- Linear static on the rectangular grid only; natural frequencies, buckling, large deflection, exact hole / notch mesh and four-sided plate refused.
- Shortcut: a support point that is not a mesh node does not hold psi (supports along mesh lines are exact).
- Fixed afterwards (`cbdd554`, AR11): the shear energy now includes the q45 coupling of angle plies; the zigzag functions use q55 and q44 as in the published theory.
- The error indicator of B6 does not include the zigzag gradients.
