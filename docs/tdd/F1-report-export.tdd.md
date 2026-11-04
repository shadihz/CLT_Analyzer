# TDD evidence: roadmap F1, report export (Word / PDF) with the model fingerprint

Source plan: the F1 plan confirmed in chat on 2026-11-04. No papers needed (software feature). Same day, the user supplied Newmark 1959 (validation/benchmarks/sources/file.pdf): row AX10 added, commit `b0fabf2`.

## User journey
- As a designer, I want to save the analysis as a Word or PDF report that names exactly which inputs produced it (input hash, program version) and holds the plots, so that a reviewer can re-run and check it.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `ab77553`: modelMeta and exportReportDoc undefined (AY block); GUI: Export report wrote text into r.docx (extractFileText: not a Word file) | | |
| exportReportDoc, modelMeta, appVersion, modelSummary, GUI Export report | | `c707262`: runAll ALL CHECKS PASSED (runGuiTest 66 of 66, runSmokeTest 36 of 36, runBenchmarks 39 of 39); pkgtool 154 files passed | below |
| Debug | a sample PDF (rendered with pdftoppm) showed a tall plot filling a page with its caption on the next: pictures capped at 16 x 11 cm. G20b failed after the new checks: the file-dialog stand-in still pointed at r.pdf, so "Load model" read the PDF (reproduced with and without the export in a short script; test fixed, product unchanged) | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | The Word report carries the input fingerprint = SHA-256 of the inputs | AY1 | PASS |
| 2 | Every report line is in the Word report, every section line as a heading | AY2 | PASS (0 missing) |
| 3 | One picture per plot, title as caption | AY3 | PASS |
| 4 | The PDF is a PDF with the fingerprint and every heading | AY4 | PASS |
| 5 | Text export unchanged | AY5 | PASS |
| 6 | Unknown file type refused | AY6 | PASS |
| 7 | Model metadata holds program version and hash | AY7 | PASS |
| 8 | GUI: Word file with the saved model's hash, report text, plots | G59 | PASS |
| 9 | GUI: PDF with the hash | G60 | PASS |
| 10 | A report that cannot be written is reported (existing) | G22 | PASS |

## Known gaps (also in the roadmap, X21-X24)
- No git commit id in the fingerprint; default Report Generator styles (no template / logo); every plot with content goes in; no locked or signed PDF.
- The fallback without Report Generator (save as text) is not tested: Report Generator is installed here.
- A PDF of the full report takes about 10-20 s.
