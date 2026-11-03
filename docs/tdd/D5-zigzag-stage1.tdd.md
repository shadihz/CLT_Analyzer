# TDD evidence: roadmap D5 stage 1, refined zigzag theory in closed form (the gate)

Source plan: the D5 plan confirmed in chat on 2026-11-03 (no plan file), stage 1 only. Test runner: MATLAB R2025b, `runValidation` rows, `runBenchmarks` column ErrRZT; `runAll` for everything.

## User journey
- As a designer of thick sandwich and laminate plates, I want results that stay within the accuracy targets (2 percent global, 5 percent local stresses), where first-order shear theory misses them today.

## Why D5 (the roadmap condition)
FSDT against 3-D elasticity (existing runBenchmarks rows): sandwich sxx a/h = 10 off 14.1 percent (S1), sandwich w a/h = 4 off 3.4 percent (Z4), cross-ply w a/h = 10 off 10-16 percent (P2, Z2, U1).

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `0e2f1aa`: `Undefined function 'rztNavier'` (runBenchmarks), `'rztZigzag'` | | |
| Zigzag functions and closed form | | `8f33d9f` | AP1-AP7 pass; runBenchmarks unchanged Pass, new column ErrRZT |
| Debug | two test mistakes, not code: AP1 used `LA`, which is reused at line 702 for a 2-ply aluminium laminate; AP1 gave a row vector to rec (max without 'all') | same | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Zigzag zero at both faces, slope beta per ply, soft core beta > 0 > stiff faces | AP1 | PASS (2e-16) |
| 2 | One material and angle: no zigzag | AP2 | PASS |
| 3 | One material a/h = 10: closed form = plate solver with shear factor 1 | AP3 | PASS (0.07 percent) |
| 4 | GATE sandwich w a/h = 4 within 2 percent of elasticity | AP4 | PASS (0.59 percent; FSDT 3.4) |
| 5 | GATE sandwich top-face sxx a/h = 10 within 5 percent | AP5 | PASS (0.29 percent; FSDT 14.1) |
| 6 | Thin sandwich a/h = 100 agrees | AP6 | PASS (0.05 percent) |
| 7 | Cross-ply [0/90/0] w a/h = 10 better than FSDT | AP7 | PASS (2.0 against 12.5 percent) |

Full ErrRZT column (percent, FSDT FE in brackets): P1 2.8 (16.1), P2 2.0 (12.5), P3 0.9 (5.1), P6 3.1 (13.1), P7 0.8 (3.8), P10 1.0 (5.1), S1 0.3 (14.1), S2 0.1 (4.0), Z1 1.6 (11.6), Z2 1.0 (10.0), Z4 0.6 (3.4), U1 2.1 (12.8), V1 0.0 (0.4); all thin rows below 0.2.

## Known gaps
- Closed form only: simply supported, Qbar16 = Qbar26 = 0, sine or uniform load. The plate solver and the GUI still use FSDT; stage 2 (element) and stage 3 (GUI) are not built.
- Cross-ply at a/h = 4 still 2.8 percent and sxx a/h = 10 3.1 percent: RZT gains less where the shear moduli of the plies differ little.
- The q45 shear coupling of angle plies is left out of the zigzag functions.
