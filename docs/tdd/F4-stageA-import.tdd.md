# TDD evidence: F4 stage A, material import from CSV with mean, SD and source

Source: roadmap F4 and the user's request "Yes, build F4 the optional book chapter is in the directory but I can't provide 1 and why not do "Left for later" now!?" (no sample CSV, so the format follows the NCAMP and CMH-17 tables; the left-for-later items are stages B and C).

## User journeys
- As an engineer, I import a material from a lab CSV (mean, SD, n, source, any common unit) and analyse with it; the report says where the data came from.
- As an engineer, I use B-basis strengths computed from the mean, SD and n, or random inputs for the Monte Carlo from the SDs.
- As an engineer, I keep imported materials in my own library and see them at every start.

## Task report
| Task | RED (commit) | GREEN | Guarantee |
|---|---|---|---|
| Tests first | `c61c0b7`: no import / export functions, materialLibrary takes no user file, no GUI import | | |
| Implementation | | runAll: runValidation 434 of 434, runSmokeTest 36 of 36, runBenchmarks 39 of 39, runGuiTest 84 of 84, checkDependencies passed (171 files); pkgtool check passed | below |
| Debug | exported numbers printed with 17 digits (10.300000000000001): now the 15-digit form unless it does not read back exactly | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Export then import gives the same rows and statistics | BF1 | PASS |
| 2 | ksi / Msi / F inputs = the SI values | BF2 | PASS |
| 3 | B-basis from NCAMP F2tu RTD mean, SD, n = 7.595 ksi (52.37 MPa) | BF3 | PASS |
| 4 | Missing, negative, impossible values refused with their identifiers | BF4 | PASS |
| 5 | Monte Carlo inputs from the SDs (Weibull strengths, CoV = SD / mean) | BF5 | PASS |
| 6 | Wide layout with ';' and decimal commas = long layout | BF6 | PASS |
| 7 | One material per environment; the user library file appears in materialLibrary | BF7 | PASS |
| 8 | GUI import with status (estimates listed) | G76 | PASS |
| 9 | Statistics saved in model files; Monte Carlo inputs from them | G77 | PASS |
| 10 | Saving to the user library | G78 | PASS |

## Known gaps
- Basis values from raw test data per batch (pooling, ANOVA) remain roadmap X26; the B-basis option uses the single-sample normal factors.
