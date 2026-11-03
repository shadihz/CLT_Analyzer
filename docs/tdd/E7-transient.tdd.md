# TDD evidence: roadmap E7, transient dynamics (Newmark) with time-history playback

Source plan: the E7 plan confirmed in chat on 2026-11-03; paper supplied by the user: Khdeir and Reddy 1989 (Compos. Sci. Technol. 34); Newmark 1959 only as its one-page closure (not used). Data and readings: validation/benchmarks/khdeir1989.source.txt.

## User journey
- As a designer, I want the plate's response to a sudden, pulsed or periodic load over time, the peak and its dynamic amplification, and to play the motion, so that I can design for impact-like and vibrating loads.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `5cecf32`: plateSolve has no transient analysis (no Res.trans); GUI: no trHist control | | |
| plateNewmark, transient branch in plateSolve, plateAtStep for time, GUI section, report, playback, save / load | | `62f84c3`: runAll all passed (382, 36, 39, 64) | below |
| Debug | rigid in-plane modes (stab off) were taken as the first frequency (Rayleigh and the default step wrong): skipped as in the modal path; the static reference was singular for the same reason (tiny shift); AX1 first used dt = T1/40 (method phase error) and then showed 2.3 percent from higher modes excited by the nodal sine load (tolerance 3 percent, stated); AX7 compares during the pulse (element period 0.27 percent short, phase error grows after); Fig. 1(a) first read at 90 dpi (1.1 in, 0.96 ms), corrected at 220 dpi (0.98 in, 1.23 ms); two of my sed edits misfired (comments swallowing code; an empty line number inserted two lines after every line of the GUI file, removed again by their unique text) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Step in the shape of mode 1: w_static (1 - cos w1 t) | AX1 | PASS (2.3 percent, higher modes) |
| 2 | Energy conserved over 100 periods | AX2 | PASS (1e-11) |
| 3 | Period elongation of the method | AX3 | PASS (3e-5) |
| 4 | Logarithmic decrement | AX4 | PASS (0.4 percent) |
| 5 | Slow ramp ends static | AX5 | PASS (0.2 percent) |
| 6 | Half-sine shock spectrum | AX6 | PASS (0.3 percent) |
| 7 | Khdeir-Reddy: elements = exact FSDT during the pulse | AX7 | PASS (1.4 percent) |
| 8 | Khdeir-Reddy Fig. 1(a): peak and period (read) | AX8 | PASS (peak 25.2 / 24.9 mm; period 1.34 / 1.23 ms within 12 percent) |
| 9 | Playback states = stored history; large deflection refused | AX9 | PASS |
| 10 | GUI transient run, plot, report | G57 | PASS |
| 11 | Settings saved | G58 | PASS |

## Known gaps (also in the roadmap, X18-X20)
- The 9 percent period difference to Khdeir and Reddy's Fig. 1(a) is unexplained (static level agrees).
- Linear, grid mesh only; one history scales all loads; no impact, explicit integration or transient thermal loads.
