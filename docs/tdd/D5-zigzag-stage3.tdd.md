# TDD evidence: roadmap D5 stage 3, refined zigzag theory in the GUI

Source plan: the D5 stage 3 plan confirmed in chat on 2026-11-03. Test runner: MATLAB R2025b; runAll.

## User journey
- As a designer, I want to choose the refined zigzag theory for a thick sandwich in the GUI, and have the report say which theory and how far it is checked.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `6bed26d`: AS3, AS4 fail; runGuiTest stops in pick (no plateTheory control). AS1, AS2 passed already | | |
| Dropdown, input, report header, save / load, accuracy line, trust notes, refusal hint | | `4a6772c`: runAll all passed (343, 36, 39, 53) | below |
| Planned but dropped | error indicator with the zigzag gradients: AS1 and AS2 already pass with the membrane and bending resultants, no failing case found, so no code was added | | known gap |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Error indicator on an RZT result: constant stress gives zero | AS1 | PASS |
| 2 | Error-target mesh with RZT meets 5 percent, w within 0.1 percent of 3-D elasticity (Pagano sandwich, uniform pressure, row V1) | AS2 | PASS (4 rounds, 43 x 43) |
| 3 | Thick cross-ply with RZT: CHECKED note instead of the FSDT warning | AS3 | PASS |
| 4 | Accuracy report names RZT | AS4 | PASS |
| 5 | Sandwich example with RZT: report names it, w differs from FSDT | G44 | PASS |
| 6 | RZT + large deflection: refusal in the status line | G45 | PASS |
| 7 | RZT + natural frequencies: refusal in the status line | G46 | PASS |
| 8 | Theory saved with the model | G47 | PASS |

Screenshot check: sandwich example (carbon faces, 20 mm PVC foam) with RZT: solved in 0.05 s, 2975 DOF, header and accuracy line name RZT, trust note CHECKED with the RZT numbers; the dropdown fits the Analysis tab.

## Known gaps
- The B6 error estimate uses the membrane and bending resultants only (no zigzag gradients); AS2 shows the mesh still converges.
- RZT only for the linear static analysis on the rectangular grid.
