# TDD evidence: roadmap C5, result viewer (and the C3 buckling animation)

Source plan: the C5 plan confirmed in chat on 2026-11-03 ("Yes, build C5 with checking buckling animation from C3"). Test runner: MATLAB R2025b, `runValidation` rows and `runGuiTest` checks; `runAll` for everything.

## User journeys
- As a designer, I want to click a point and see everything there (node and element, every ply), so that I can read a value without changing the shown field.
- As a designer, I want the worst elements listed, a section cut in every 3D view, and fixed views (top, front, side) or my own rotation kept.

## C3 buckling check (gap of the C3 run)
Start-up plate, left edge set to "Fixed (all DOF)" so the in-plane load is carried, edge line load on the right edge, Buckling load factor: mode 1 at 0.6103. Exported GIF, frames 1, 12 and 24 read back: flat, about half, full amplitude; axes fixed. Without an in-plane support the solver refuses with a clear message (as designed).

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Query, worst list, clip mask | `432220e`: `Undefined function 'plateQuery'` | `2656254`: AN1-AN6 pass, AL1-AL9 still pass, runValidation 303 of 303 | AN1 nearest node and its w; AN2 element at its centre and its values; AN3 hole gives no element on a mapped mesh; AN4 order, NaN left out, short lists; AN5 the cut rule of plateSolid; AN6 no cut keeps all active elements |
| GUI | `b0baaff`: query mode and view presets missing | `4b5f84d`: G33-G36 pass, runGuiTest 42 of 42 | G33 query at a node equals the probe there; G34 worst list starts with the element of the largest failure index; G35 cut in the true deformed view; G36 Top survives a redraw, keep mine keeps a hand-set view |
| Debug | screenshot: Top view collapsed the 3D panel, MATLAB warned (camera up vector); G36 extended to fail on the warning: RED | `7350abb`: y up in Top view, G36 passes | no warning, panel drawn |

Looked at by screenshot: plate with a hole (mapped mesh: query at the hole edge, Top view, cut y <= 100), four-sided plate (query; a click outside the outline is ignored), sandwich (query lists the core as "ply 5 (core)"; real-thickness view with the core drawn thinner).

## Final run
`runAll`: runValidation 303 of 303, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 42 of 42, checkDependencies passed (134 files); `pkgtool check` passed.

## Known gaps
- Tsai-Wu ply failure indices can be negative; the query prints them as they are.
- Found, not part of C5: after switching off the four-sided plate, a stayed at the outline's bounding box (360 instead of 300). Fixed afterwards, G37.
- Cuts only along x or y; camera positions are not saved with the model.
