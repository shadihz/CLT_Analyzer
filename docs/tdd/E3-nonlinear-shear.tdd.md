# TDD evidence: roadmap E3, nonlinear in-plane shear (Ramberg-Osgood)

Source plan: the E3 plan confirmed in chat on 2026-11-03; data from the paper the user placed in validation/benchmarks/sources (Soden, Hinton, Kaddour 1998, doi 10.1016/S0266-3538(98)00078-5). The plan named Figs 11-14; the curves are in fact printed as Tables 4-7 (Figs 1-4 plot them), so no digitising was needed.

## User journey
- As a designer of matrix-dominated laminates (+-45, +-55), I want the in-plane shear softening of the plies in the laminate analysis and the ply discount, so that +-45 tests and shear-dominated laminates are predicted closer to the measurements.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Data, tests first | `85e37ab`: Undefined function 'shearLaw'; GUI stops in setBox (no nlShear control) | | |
| shearLaw, shearLawData, cltSecant, progressiveFailure opt.ro, shearTest45, buildReport ro, GUI | | `1d0cf82`: AT1-AT7, G48-G49; runValidation 350 of 350, runSmokeTest 36, runBenchmarks 39, runGuiTest 55 of 55 | below |
| Debug | AT7 gave buildReport a bare cltAnalyze result (needs cls, fail); runAll stopped in failCalc: AQ5 (B8) had overwritten FK; a sed edit joined a continuation line in the GUI | `1d0cf82` | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Ply law: stress satisfies the law, secant, K = Inf linear | AT1 | PASS (2e-16) |
| 2 | No law: secant analysis = linear CLT | AT2 | PASS |
| 3 | [+-45]s in tension: tau12 = sx/2, ex - ey = gamma12(tau12) | AT3 | PASS (4e-10) |
| 4 | Stored fits against the measured curves | AT4 | PASS (max 3.4 percent; AS4 0.3, T300 0.1) |
| 5 | +-55 tubes: nonlinear shear not worse than linear | AT5 | PASS (66 -> 58 percent mean error) |
| 6 | Ply discount without a law unchanged | AT6 | PASS |
| 7 | Report shows the +-45 block and the source | AT7 | PASS |
| 8 | GUI option shows the block | G48 | PASS |
| 9 | Option saved with the model | G49 | PASS |

Report check (AS4/3501-6 from the library): tau12 = 32.1 / 55.4 / 79.1 MPa at 0.5 / 1 / 2 percent against Table 4: 32.5 at 0.507, 55 at 0.991, 79 at 2.0. A [+-45]s laminate keeps the same failure loads (its ply stresses are fixed by equilibrium); only the strains change.

## Known gaps
- Shear law only for materials whose name contains 3501, 914, MY750 or LY556 (the measured curves); others stay linear. No user-entered K, n yet.
- Laminate analysis and ply discount only; the plate solver keeps linear shear.
- +-55 tubes still 58 percent mean error: the ply discount dominates (needs a crack model).
