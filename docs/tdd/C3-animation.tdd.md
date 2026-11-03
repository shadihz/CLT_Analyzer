# TDD evidence: roadmap C3, animation

Source plan: the C3 plan confirmed in chat on 2026-11-03 (no plan file). Test runner: MATLAB R2025b, `runValidation` rows and `runGuiTest` checks; `runAll` for everything.

## User journeys
- As a designer, I want to see a vibration mode move and a buckling mode grow, so that I understand the mode.
- As a designer, I want to see a large-deflection plate (also a sandwich) take its load step by step, and save it as GIF or MP4 for a report.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Frames, step history, export | `ef2a269`: `Undefined function 'plateAnimFrames'` | `885d3c1`: AM1-AM5 pass, runValidation 296 of 296 | AM1 mode cycle cos(2 pi k/n); AM2 growth 0 to exactly 1; AM3 ramp passes every solved step, no extrapolation; AM4 stored steps reproduce each step max w and the final result; AM5 every frame written to GIF and MP4 |
| GUI Play / Export | `2ce63ee`: Play button missing | `760c1fe`: G29-G31 pass | G29 a mode plays 24 frames and ends on its start; G30 the sandwich in the real-thickness view keeps its drawn layout while playing; G31 GIF has the chosen number of frames |
| Check and debug | frames from real exports: GIF colours wrong after frame 1, frames only the inner plot box, 3 to 5 s per frame, axes jumping | AM6 and G32 RED, then `7a1c2e6` and this commit: GREEN | AM6 a GIF keeps every frame's colours; G32 frames show the whole view (title, colour bar), at least 900 x 600 |

Debug notes: the 10-minute export was getframe on the app window (5.5 s per frame for the axes, 3.1 s for the window); a hidden plain figure takes 0.04 s. animWrite moved from gui_helpers to utils: validation may not call gui_helpers (checkDependencies).

## Final run
`runAll`: runValidation 297 of 297, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 38 of 38, checkDependencies passed (131 files); `pkgtool check` passed.

## Known gaps
- Buckling growth not shown on screen in this run (no buckling case in the examples without editing loads); AM2 covers its frame factors and it uses the same mode path as G29.
- Fixed axes during playback: checked by screenshot (first and last frame of the sandwich ramp), no automated check.
- A large-deflection result saved before this change has no step history: Play falls back to a linear ramp and says so.
- Time-history playback needs E7.
