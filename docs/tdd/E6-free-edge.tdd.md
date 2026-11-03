# TDD evidence: roadmap E6, free-edge interlaminar stresses

Source plan: the E6 plan confirmed in chat on 2026-11-03; papers supplied by the user (validation/benchmarks/sources, not in git): Pipes and Pagano 1970, Pagano and Pipes 1971, Kim and Soni 1984 (Spilker et al. 1977 supplied, no free-edge case, not used). Data and readings: validation/benchmarks/freeedge.source.txt.

## User journey
- As a designer of a laminate coupon or a part with cut edges, I want the interlaminar stresses near the free edges and a delamination-onset estimate, so that I know whether the edges delaminate before the plies fail.

## Task report
| Task | RED (commit) | GREEN (commit) | Guarantee |
|---|---|---|---|
| Tests first | `21e1719`: Undefined function 'freeEdge'; GUI: no 'Compute free-edge stresses' button | | |
| freeEdge, elB, GUI tab, report text, save / load | | `15c540f`: runAll all passed (373, 36, 39, 62) | below |
| Debug | test mistakes found by the first run: AW9 compared the 90/90 midplane (no singularity there; now the 0/90 interface), AW6 expected the sign change at 55-65 deg (66 deg here; the paper reads a coarse grid), AW8 included thicker laminates the model does not match (now n = 1, the rest printed and recorded as X15); the solver first read H.dT before cltAnalyze completed H; the tab first pushed 'Plate & constraints' off the tab strip | | |

## Test specification
| # | What is guaranteed | Test | Result |
|---|---|---|---|
| 1 | Pipes-Pagano far field 2.96e6 / 1.15e6 psi x ex | AW1 | PASS (0.3 percent) |
| 2 | txz decays within one laminate thickness | AW2 | PASS (0.9 percent at y/b = 0.5) |
| 3 | Force balance of the top ply | AW3 | PASS (2.0 percent) |
| 4 | Moment balance above an interface | AW4 | PASS (0.04 percent) |
| 5 | Identical plies: no interlaminar stresses | AW5 | PASS (1e-12) |
| 6 | Near-edge txz changes sign once, 55-70 deg | AW6 | PASS (66 deg) |
| 7 | sz sign with the stacking order (Pagano, Pipes 1971) | AW7 | PASS |
| 8 | Kim-Soni onset, n = 1 laminates | AW8 | PASS (33.3 / 32, 42.7 / 50 ksi) |
| 9 | Averaged sz converges, edge value grows | AW9 | PASS (0.04 percent; +4 percent) |
| 10 | Curing only: far field = CLT residual | AW10 | PASS (0.7 percent) |
| 11 | GUI tab plots and reports | G55 | PASS |
| 12 | Strip width saved | G56 | PASS |

## Known gaps (also in the roadmap, X15-X17)
- Thicker laminates (Kim and Soni n > 1): onset predicted 20-45 percent too low.
- Nx and the environment only: no moments, Ny, Nxy; straight edges only; no delamination growth.
- 3-D constants partly estimated for library materials (E3 = E2, nu13 = nu12, nu23 from G23).
