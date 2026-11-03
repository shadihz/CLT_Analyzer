# TDD evidence: roadmap B8, edge line loads and in-plane patch loads on the quadrilateral meshes

Source: the B8 plan confirmed in chat on 2026-11-03 after the user's screenshot (V-notch preset, exact mesh, edge line load on the right; SOLVE PLATE gave "Edge line loads are not supported on quadrilateral meshes yet"). Reproduced first: ticking the exact mesh only marks the model changed; the message comes at SOLVE PLATE from plateQuadAssemble.

## User journey
- As a designer, I want to pull a notched or holed plate by an edge load on the exact mesh, so that I get the accurate notch stresses with the load I actually have.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `88a649e`: AQ rows stop with "Edge line loads are not supported on quadrilateral meshes yet"; runGuiTest 47 of 49 (G42, G43) | | |
| Loads in plateQuadAssemble, corners in plateSolveSkew, GUI refusal removed | | `465aa96`: AQ1-AQ7, G42, G43 pass; runValidation 328 of 328, runGuiTest 49 of 49 | see below |
| Debug | AQ4 off by 1.4 percent: on map [8 8 6] only 3 large elements in the averaging band; refined 10.51, 10.51, 10.40 against the grid 10.37, 10.37 N/mm, so the test uses the fine map (0.4 percent). G42/G43 hit "In-plane loads ... are not carried by any in-plane constraint": the preset has only simply supported edges, and the grid mesh refuses the same model, so the checks fix the left edge first | `465aa96` | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Edge line load = the hand-made consistent nodal forces (hole, exact mesh) | AQ1 | PASS (1e-15) |
| 2 | Part of an edge, ends inside elements: total = q (s2 - s1) | AQ2 | PASS |
| 3 | Notch open on the loaded edge: nothing on the mouth | AQ3 | PASS |
| 4 | Exact notch mesh against the grid: Nx near the loaded edge | AQ4 | PASS (0.4 percent) |
| 5 | Inclined side of the four-sided plate: total = q x side length, plate axes | AQ5 | PASS |
| 6 | In-plane patch over the plate: total = q x mesh area | AQ6 | PASS |
| 7 | Reactions balance the edge load | AQ7 | PASS |
| 8 | The user's case solves in the GUI | G42 | PASS |
| 9 | Four-sided plate with an edge line load solves | G43 | PASS |

Screenshot check: the user's case (V-notch at the left edge, exact mesh, qx = 10 N/mm on the right, left edge fixed) solves in 0.12 s, Nx about 10 N/mm far from the notch, peaks at the flanks.

## Known gaps
- No edge-frame (normal / tangential) load option on inclined sides.
- Pre-existing, not from B8: runGuiTest prints "Camera up vector must be independent from camera direction" at line 35 (the C5 'Keep mine' step after a Top view, height-map mode); G36 checks only the Top-view redraw.
