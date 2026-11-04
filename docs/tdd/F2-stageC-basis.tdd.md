# TDD evidence: roadmap F2 stage C, basis values from test data and batch runs

Source plan: the stage C plan confirmed in chat on 2026-11-04. Documents supplied: CMH-17-1H Vol. 1 Ch. 8, NCAMP NCP-RP-2009-028 Rev B, Natrella 1963, Stephens 1974, Stephens 1977, Hanson and Koopmans 1964. Readings: validation/benchmarks/basisvalues.source.txt.

## User journeys
- As a designer, I want B- and A-basis values from my coupon results, computed as CMH-17 does, so that I can use allowables instead of mean strengths.
- As a designer, I want to run several saved models in one go and get one table row per model, so that I can compare design variants.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `4c265a6`: basisValues undefined (BC block); GUI has no basis study or batch run | | |
| study/basisValues, kFactor, weibullV, private basisTables; GUI basis study and batch run; save / load | | `8630d95`: runValidation 416 of 416, runSmokeTest 36 of 36, runBenchmarks 39 of 39 (runAll); runGuiTest 76 of 76 (rerun after two test fixes: a 2-D any() and an assignment through findall(...).Value that MATLAB reads as a variable); checkDependencies and pkgtool passed (163 files) | below |
| Debug | first kFactor (exact z) used for the basis values missed CMH-17 Table 8.5.10 by 0.0017: the table used z = 1.282; switching to 1.282 then missed STAT17's normal B (61.44 against 61.5): STAT17 and NCAMP use the table below n = 16 and the approximations above, so basisValues does the same and kFactor stays exact; the printed Weibull V approximation is 0.7 % off at n = 16 (tolerance 0.8 %, recorded); Natrella's small-n entries checked against nctinv (0.07 % off; relative tolerance 0.1 %); GUI: a Statistics Toolbox function (range) replaced; the inputs row was too low for the batch button (screenshot) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | STAT17 Example 1: every printed number | BC1 | PASS (max 0.91 of half the last digit) |
| 2 | ... chosen method nonparametric, outlier 44.322 | BC2 | PASS |
| 3 | Normal tolerance factors = CMH-17, Natrella; approximation within 0.2 % | BC3 | PASS |
| 4 | Weibull V = tables, approximation within 0.8 % | BC4 | PASS |
| 5 | NCAMP single-point Normal and Mod CV basis values | BC5 | PASS (0.011, limit 0.03) |
| 6 | Stephens 1974 A2* = 1.095 | BC6 | PASS (1.0954) |
| 7 | OSL rejections 5 %, B-basis coverage 95 % (simulation) | BC7 | PASS (0.055 / 0.057; coverage within 0.007) |
| 8 | Rank method at n = 30, non-positive data, refusals | BC8 | PASS |
| 9 | GUI basis study (CMH-17 example) | G68 | PASS |
| 10 | GUI batch run, window restored | G69 | PASS |
| 11 | Settings saved | G70 | PASS |

## Known gaps
- Single sample only: batches are not considered (k-sample Anderson-Darling, ANOVA, pooling across environments: X26, high priority); three-parameter Weibull, report block, material library (X31).
- The batch run gives laminate results only (the plate is not solved per model).
