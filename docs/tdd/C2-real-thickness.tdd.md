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

## Follow-up: gaps of the first run, sandwich layout
Run on the sandwich example (carbon faces 1 mm on a 20 mm foam core), the V-notch and the four-sided plate, by screenshot:
- V-notch and four-sided plate: correct (walls follow the notch and the inclined edges; cut works on both).
- Found: plies 8 and 9 had the colours of plies 1 and 2 (lines has 7 colours); the core took a ply and a 0 degree colour; the faces were hairlines at any one thickness factor; the top face showed z = 0, the core, not the face; the title was cut off.

| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Drawn depths, sandwich layout, colours | `86c34b6`: AL9 error 9.5, G25-G27 fail | `dfae000`: AL9, G25-G27 pass | AL9 zDraw sets the drawn interfaces; G25 one colour per ply (8 plies); G26 core grey; G27 faces drawn at least half the drawn core, title says "core drawn" |
| Default depth | `dfae000`: G28 fails | this commit: G28 passes | G28 empty z = top surface, so a sandwich shows its face |

Final run: runValidation 291 of 291, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 34 of 34; pkgtool check passed.

## Known gaps
- No coverage tool for MATLAB here: coverage is by the rows above, not a percentage.
- Auto mode shrinks a sandwich core in the drawing (the factor is in the title); a thickness factor set by hand draws the core true to scale.
- Cut only along x = constant or y = constant. Nodal averaging smooths the top face colour, as in C1.
