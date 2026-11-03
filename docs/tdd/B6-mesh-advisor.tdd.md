# TDD evidence: roadmap B6, mesh advisor (levels 1 and 2)

Source plan: the B6 plan confirmed in chat on 2026-11-03 (no plan file). Test runner: MATLAB R2025b, `runValidation` rows and `runGuiTest` checks; `runAll` for everything.

## User journeys
- As a designer, I want the mesh made fine where the stresses change fast (holes, notches, point loads and supports, clamped edges) without placing the grading myself.
- As a designer, I want to give a target error and get a mesh that meets it, with a report of each round, so that I know how far to trust the stresses.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `9100d96`: runValidation stops with `Undefined function 'plateMeshAdvice'`; runGuiTest stops in `pick` (no `meshMode` control) | | |
| Scenario rules, indicator, adaptive loop, GUI | | `051d102`: AO1-AO11 and G38-G41 pass, runAll all passed (runValidation 314 of 314, runGuiTest 47 of 47) | see the table below |
| Check and debug | G38 failed: it expected a hole and a fixed edge on the start-up plate, which is simply supported under pressure with no hole; the advisor was right to keep it uniform. The test now adds its own hole | `051d102` | G38 grades toward the hole it adds |
| Screenshots | clipped dropdown text ("Auto: scen..."); in error mode the report called the final sizes "scenario rules" | `051d102`: shorter items, "the start mesh was graded toward" | layout checked on the geometry tab |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Elements across a hole are smaller than the rest, in x and y | AO1 | PASS |
| 2 | The elements under a point load are the smallest | AO2 | PASS |
| 3 | Clamped edge graded, free edge not | AO3 | PASS |
| 4 | Nothing to grade toward (simply supported, pressure): uniform lines | AO4 | PASS |
| 5 | Same element count, 0 to plate size, increasing, size ratio as asked | AO5 | PASS |
| 6 | Indicator is zero for a constant stress state on a graded mesh | AO6 | PASS (9e-16) |
| 7 | Indicator halves when the elements are halved | AO7 | PASS (0.235 -> 0.129) |
| 8 | Adaptive mesh meets 5 percent and matches the Navier series | AO8 | PASS (8x8 -> 44x44, 13.721 against 13.715 mm) |
| 9 | Adapted mesh beats a uniform mesh with the same elements | AO9 | PASS (8.1 against 10.9 percent) |
| 10 | Mapped or four-sided input refused with plateMeshAdapt:mesh | AO10 | PASS |
| 11 | Unreachable target stops at the element limit and says so | AO11 | PASS |
| 12 | GUI: scenario mode grades toward a hole | G38 | PASS |
| 13 | GUI: error mode writes the round table and verdict | G39 | PASS |
| 14 | GUI: manual grading off in auto modes; auto off with the four-sided outline | G40 | PASS |
| 15 | Mesh mode and target saved with the model | G41 | PASS |

## Screenshot and live checks (MATLAB session)
- Plate with a hole r = 30, scenario: element size x 7.18..21.5 mm, y 8.02..23.9 mm; error target 5 percent: 24x16 -> 106x71 in 4 rounds (16.9, 9.1, 5.4, 4.45 percent), 1.5 s.
- All edges clamped, pressure: start mesh graded toward all four edges; 24x16 -> 116x77, max |w| 0.85647, 0.85886, 0.85939, 0.85903 mm.
- Sandwich example (clamped): 24x16 -> 116x77, estimate 19.9, 9.9, 5.1, 4.2 percent; max |w| 0.0054576 -> 0.0054436 mm.

## Known gaps
- No coverage tool for MATLAB here: coverage is by the rows above, not a percentage.
- Grid mesh only: a whole column and row is refined, not a spot; level 3 (local refinement) needs B4. The mapped hole mesh and the four-sided outline keep their own meshes.
- The estimate covers the membrane and bending resultants, not transverse shear or interlaminar stresses; it is the energy norm, not a pointwise stress error.
- Rounds are linear static; with large deflection or for eigenvalues the final mesh is reused without its own estimate.
- Simply supported edges and distributed loads (also patch-load edges) are not graded toward in level 1; level 2 picks them up if the error is there.
