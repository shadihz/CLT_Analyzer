# TDD evidence: F4 stages B and C, correlated Monte Carlo inputs and material tables from NCAMP / CMH-17 PDFs

Source: the user's request "Yes, build F4 the optional book chapter is in the directory but I can't provide 1 and why not do "Left for later" now!?". The left-for-later items of the F4 plan were correlated Monte Carlo inputs (X27, stage B) and importing the CMH-17 / NCAMP tables directly from the PDFs (stage C).

## User journeys
- As an engineer, I state that two random inputs move together (e.g. E1 with Xt, Nx with Ny) and get the probability of failure with that correlation.
- As an engineer, I import a material straight from an NCAMP report or CMH-17 Vol. 2, one material per environment, with mean, SD, n, the document's B-basis values and the table as source.

## Task report
| Task | RED (commit) | GREEN | Guarantee |
|---|---|---|---|
| Tests first | `ce9dc04`: BG1-BG3 and BG5 fail (monteCarlo ignores opt.corr: rho 0.7 gives the independent POF, Spearman -0.003 instead of 0.786; no refusals); GUI run stops at the missing 'Import materials...' button; no correlation field | | |
| Stage C order | the parser (materials/importMaterialPDF) was prototyped against the two documents before rows BF8-BF11 were written, so these rows passed when first run; their RED is the GUI check G79 (no PDF route) | | |
| Implementation | | runAll: runValidation 443 of 443, runSmokeTest 36 of 36, runBenchmarks 39 of 39, checkDependencies passed (173 files); runGuiTest 87 of 87 after the G80 test fix and the G81 product fix; pkgtool check passed | below |
| Debug | Xpdf pdftotext (Git for Windows) first on the path: other column layout, poppler now first; CMH-17 labels shift columns between properties and the last property of a table was not stored; 'E 2t' with a space; wet columns marked only on the Equilibrium line; E2 / S fallbacks (E2c, nu12c, F12 at 5 %); Studies controls row too short (correlation field hidden); G80 first ran on a stale analysis (test fix: Analyze first), then showed a real bug: imported materials without Zt / GIc / GIIc (0) blocked every analysis even unused; now only used materials need them (G81) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | POF with correlated normal strength and load = closed form at rho 0 and 0.7 | BG1 | PASS (error 0.64 binomial sigma) |
| 2 | Copula keeps Weibull / lognormal marginals; rank correlation = (6/pi) asin(rho/2) | BG2 | PASS (0.7864 vs 0.7859) |
| 3 | Per-sample path: correlation 0.6 kept, lambda = Xt h / Nx | BG3 | PASS (0.609) |
| 4 | Identity matrix = the independent run, sample for sample | BG4 | PASS |
| 5 | Five wrong matrices refused | BG5 | PASS |
| 6 | NCAMP PDF = the report's summary Table 3-3 | BF8 | PASS (exact) |
| 7 | CMH-17 T700GC/2510 = Tables 2.2.1.1(a)-(g) (page images) | BF9 | PASS (exact) |
| 8 | CMH-17 IM7/8552 = NCAMP report (same data) | BF10 | PASS (0.15 %) |
| 9 | Incomplete text, CSV file, missing PDF refused | BF11 | PASS |
| 10 | GUI import of the NCAMP PDF with the report's B-basis | G79 | PASS |
| 11 | GUI correlations used, refused when wrong, saved with the model | G80 | PASS |
| 12 | Unused imported materials without Zt, GIc, GIIc do not block the analysis; used, the message names them | G81 | PASS |

## Known gaps
- Rows BF8-BF10 and G79 need the PDFs in validation/benchmarks/sources (not in git); without them they are marked SKIPPED.
- Nataf adjustment, correlations from test data, micromechanics drivers: X36. More document layouts, header data (ply thickness, density), laminate data: X35. Editing the user library in the GUI: X37.
