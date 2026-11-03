# TDD evidence: roadmap C2, real thickness view

Source plan: the C2 plan confirmed in chat on 2026-11-03 (no plan file). Test runner: MATLAB R2025b, `runValidation` rows and `runGuiTest` checks; `runAll` for everything.

## User journeys
- As a designer, I want to see the plate with its real thickness and its plies, so that I can tell which ply is where.
- As a designer, I want the stress drawn through the plies and on a section cut, so that I can see where it jumps between plies.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Solid geometry | `1b98f7d`: `Undefined function 'plateSolid'` | `b1f5bed`: AL1-AL6 pass, runValidation 288 of 288 | AL1 height = exag x h; AL2 one wall per ply per free edge; AL3 cut keeps x <= value; AL4 top surface strain has the sign of the recovered top stress |
| Field at z | same | same | AL5 surface values at ply faces, linear in between; AL6 depth outside refused |
| Per-ply corners, ply argument, GUI | `37a9846`: `plateFieldAtZ: Too many input arguments`; GUI: tagged controls missing | `8fb1794`: AL1-AL8, G23, G24 pass | AL7 each wall corner belongs to its ply; AL8 interface value from the ply below on request; G23 view draws in all three colourings, 10 x h thick; G24 cut at x = 150 |
| Check and debug | screenshots: field title said "critical ply, bottom surface"; control row too wide | `ebb28b5`: title and labels fixed, runAll passed | look checked on the start-up plate with a hole |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Drawn thickness = factor x laminate thickness | AL1, G23 | PASS |
| 2 | Walls only on free edges, one per ply | AL2 | PASS |
| 3 | Section cut removes the material beyond it | AL3, G24 | PASS |
| 4 | Through-thickness motion u + z beta_x has the solver's sign (a sign-flipped copy fails this row) | AL4 | PASS |
| 5 | Ply stress at z is exact at ply faces and linear inside | AL5, AL8 | PASS |
| 6 | Depth outside the laminate is refused with plateFieldAtZ:z | AL6 | PASS |
| 7 | A stress jump between plies is drawn, not averaged | AL7 | PASS |

## Final run
`runAll`: runValidation 290 of 290, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 30 of 30, checkDependencies passed; `pkgtool check` passed.

## Known gaps
- No coverage tool for MATLAB here: coverage is by the rows above, not a percentage.
- Look checked by screenshot on the start-up plate with a hole (mapped mesh), not on the quadrilateral or V-notch meshes; G23 and G24 run on the standard mesh.
- Cut only along x = constant or y = constant. Nodal averaging smooths the top face colour, as in C1.
