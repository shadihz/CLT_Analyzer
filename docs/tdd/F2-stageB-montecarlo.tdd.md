# TDD evidence: roadmap F2 stage B, Monte Carlo of the laminate

Source plan: the stage B plan confirmed in chat on 2026-11-04. Papers supplied: Philippidis and Lekou 1998 (Compos. Sci. Technol. 58), Frangopol and Recek 2003 (Probab. Eng. Mech. 18), CMH-17-1H Vol. 1 Ch. 8. Data and readings: validation/benchmarks/montecarlo.source.txt.

## User journey
- As a designer, I want the probability that the laminate fails at the applied load when strengths, stiffness, thickness or loads scatter, its basis values and which inputs drive the scatter, so that I can design to a reliability instead of a safety factor on mean values.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `f1a3c2f`: monteCarlo undefined (BA block); GUI has no Monte Carlo study (stKind item, stRv, stMcN) | | |
| study/monteCarlo, study/basisRank, GUI Monte Carlo study, save / load | | `c7b469b`: runAll ALL CHECKS PASSED (runValidation 408 of 408, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 73 of 73); pkgtool 159 files passed | below |
| Debug | before writing tests, the papers were checked against independent calculations: our exact Tsai-Hahn quantiles match Fig. 4 (15 deg) and Figs 5-6; Philippidis Fig. 2 does not (not used); a vectorised script reproduced Frangopol Fig. 14 including its dip, so the dip is not noise; Fig. 11 not used (load CoV not stated). Build: pkgtool miscounted a block where a transpose and a string share a line (line split); a GUI callback had to be a named function | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Weibull scale, shape from mean, CoV = Philippidis Table 1 | BA1 | PASS (2.5e-4) |
| 2 | 0 deg ply, Weibull Xt: failure stress follows the Weibull law | BA2 | PASS (KS 0.0052, limit 0.0115) |
| 3 | Lognormal load only = closed form, per sample exact | BA3 | PASS (0.1116 vs 0.1101) |
| 4 | Zero CoV = deterministic first-ply and ultimate loads, both paths | BA4 | PASS (7e-16) |
| 5 | Seed repeats the run | BA5 | PASS |
| 6 | Vectorised path = per-sample path | BA6 | PASS (7e-16) |
| 7 | Basis ranks = CMH-17 Tables 8.5.12, 8.5.13 | BA7 | PASS (13 of 13) |
| 8 | Philippidis off-axis coupons 15-60 deg | BA8 | PASS (4.2 %, the 45 deg EDW reading) |
| 9 | Frangopol Fig. 14, [90/0] plate, random Nx, Ny | BA9 | PASS (0.0037, limit 0.004) |
| 10 | Drivers: Xt drives a 0 deg ply, E2 does not | BA10 | PASS (1.000, 0.005) |
| 11 | Wrong random inputs refused | BA11 | PASS (4 of 4) |
| 12 | GUI Monte Carlo: curve and summary | G65 | PASS |
| 13 | CSV of the samples | G66 | PASS |
| 14 | Settings saved with the model | G67 | PASS |

## Known gaps
- Independent inputs only (X27, high priority); laminate only, not the plate (X25); plain Monte Carlo, so failure probabilities below about 1e-4 need very many samples (X28 FORM / SORM); no Monte Carlo block in the Word / PDF report and no basis values below 29 samples (X30).
- BA9 passes with little margin (0.0037 against 0.004): the readings and both Monte Carlo estimates carry about 0.001 of scatter each; the run is seeded, so the result is repeatable.
- The Cancel button of the progress dialog is not exercised by the GUI test (the vectorised path finishes before it can be pressed).
