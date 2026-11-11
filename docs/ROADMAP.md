# CLT Analyzer - ROADMAP (future work)

Cost: S small, M medium, L large, XL very large (solver-level). Origin: (U) user, (A) assistant.

## User decisions (latest answers)
- Sandwich: foams or other light materials in contact with laminates (face sheets). No reference picture exists; design from section D below.
- MATLAB release: R2025b (current code needs R2019b or newer and is expected to run on R2025b; newer functions may be used per feature, check when adding).
- Papers / test cases: none chosen yet -> the assistant proposes candidates by literature search, the user approves.
- Mesh: triangles are NOT mandatory. WANTED: better meshes and an algorithm that detects a suitable mesh / optimises the mesh for the scenario (mesh advisor, adaptive refinement).
- Visualisation: ANSYS-like. Interpreted as: deformed-shape display with scale factor, discrete contour bands and legend, undeformed edge overlay, nodal/element result queries and path plots, section cuts, animation of mode shapes, buckling modes, load steps (ramp) AND time-history playback (needs a transient solver, item E7).
- Accuracy: the more accurate the better (see accuracy policy).

## Accuracy policy (applies to every phase)
1. Every plate result carries a discretisation-error estimate (convergence study / error indicator). Target: global quantities (deflection, frequency, buckling load) within 2 percent of the converged value, local stresses within 5 percent away from singularities.
2. Singularities (point loads, point supports, re-entrant corners, hole edges on staircase meshes) are flagged: local values there depend on the mesh and must not be quoted.
3. Model-form errors (first-order shear theory, linear material, first-ply failure) are listed separately and tested against benchmarks (A2); thick sandwich cases may need a refined theory (D5).
4. A result is called validated only with a benchmark row in runValidation or a logged comparison with cited data.

## Recommended order
Sprint 1: A5, A1, C4, C1.  Sprint 2: B0, B1, A4, A6.  Sprint 3: B2, B3, B7, A3, A2 (literature search starts in sprint 1 in parallel).  Sprint 4: C2, C3, C5, D1-D3.  Later: B6 levels 2-3, D4-D5, E, F.  Next: E6, E7, E8, E9, F1-F4 (B4 conditional).

## Phase A - Validation foundation and debugging (U)
| ID | Item | Cost | Depends on | Notes |
|---|---|---|---|---|
| A1 | Transverse shear inputs per material (G13, G23) replacing G13 = G12, G23 = E2/2.8 (A) - DONE, awaiting user check; nu23 not an input | M | - | thick plates, interlaminar shear, REQUIRED by sandwich |
| A2 | DONE for plates, sandwich, open-hole and single plies (WWFE). Laminate failure needs E2. Literature benchmark set with citations in validation/benchmarks (csv + source + tolerance) and `runBenchmarks` (U) | M-L | literature search | candidates to check: Pagano 3-D elasticity solutions, cross-ply plate deflection / frequency / buckling tables, World-Wide Failure Exercise envelopes, open-hole tension data. Every value from a cited source, none from memory |
| A3 | DONE (rows Y). Plates with holes and notches: stress-concentration checks (U) | M | B3 | closed forms: isotropic infinite plate Kt = 3, orthotropic infinite plate (Lekhnitskii), finite-width corrections |
| A4 | DONE. Mesh-convergence tool with Richardson error estimate and plot (A) | S-M | - | feeds the accuracy policy |
| A5 | DONE. Debugging pass: headless smoke test of all examples, golden-result regression, GUI checklist (U) | S-M | - | part of `runAll` (F5) |
| A6 | DONE. Accuracy report in the results text: estimated discretisation error, flagged singular locations (A) | S-M | A4 | |

## Phase B - Mesh (U)
| ID | Item | Cost | Depends on | Notes |
|---|---|---|---|---|
| B0 | DONE. Mesh abstraction layer: nodes, elements, boundary edges, element lookup, patch plots (A) | M | - | today constraints, loads, recovery and plots assume the structured grid |
| B1 | DONE. Graded structured meshes (non-uniform spacing) | M | B0 | cheapest accuracy gain |
| B2 | DONE for four straight edges (sprint 3: plateQuadMesh, plateSkewMesh, plateSolveQ, plateSolveSkew; inclined edge frames; rows T1-T10); curved outlines left for later (X48). General quadrilaterals (skew, trapezoid, curved outlines), isoparametric MITC4 | L | B0 | |
| B3 | DONE (sprint 3: plateHoleMesh O-grid with the exact circular boundary, plateSolveHole; V-notches with B7). Mapped O-grid meshes around circular holes and notches | L | B2 | exact circular boundary, enables A3 |
| B4 | Triangle meshes: **DONE at solver level** (sprint 7) plateTriMesh (polygon outline with polygon holes, constrained Delaunay, smoothing, required nodes) and the 3-node MITC3 element in plateSolveQ (static, first-order shear theory); GUI free outline, plots / probe / accuracy report on triangles, SPR and MITC3+ as X51-X54 | XL | B0, B2 | only if B1-B3 are not enough |
| B5 | Higher-order elements: **DONE** (sprint 7) 9-node MITC9 on the hole, notch and four-sided meshes (element order in the GUI); static, first-order shear theory; Q8 and large deflection / frequencies / buckling on 9 nodes as X49-X50 | L | B2 | accuracy per DOF |
| B7 | DONE except general polygon cutouts and published notch Kt charts. V-NOTCHES and polygonal cutouts (triangle, slot, polygon) in the plate solver (U). Step 1 (M): triangular / polygon cutout by element masking like the existing shapes, flagged as staircase and tip singularity (indicative only). Step 2 (L): flanks and tip resolved by a conforming mesh (mapped / graded around the tip), notch-tip stress-intensity or Kt versus published values (Peterson charts, Neuber) | M / L | B0, B2 (step 2), B3 | sharp tip is a singularity: report notch stress intensity or a stress at a stated distance, never the peak element value; links to A3 and E1 |
| B6 | DONE levels 1 and 2 (rectangular grid; level 3 waits for B4). MESH ADVISOR (U): level 1 scenario rules - detect holes, notches, point loads and supports, load/constraint edges and grade the mesh toward them; level 2 error-driven - coarse solve, error indicator (stress jump / recovery), regrade the mesh lines, repeat until the target error (accuracy policy) is met, with a convergence report; level 3 true local refinement (needs B4). GUI: Mesh = Uniform / Graded / Auto with target accuracy | M (L1) / L (L2) / XL (L3) | B0, B1, A4 | |
| B8 | DONE (load components in plate axes; no edge-frame option). Edge line loads and in-plane patch loads on the quadrilateral meshes (exact hole / V-notch mesh B3, B7; four-sided outline B2), today refused by plateQuadAssemble ("Edge line loads are not supported on quadrilateral meshes yet"). Line load: consistent nodal forces on the mesh edges that lie on the loaded plate edge between s1 and s2 (the validation helper edgeTensionInput does this by hand for tension); on an inclined edge of the four-sided outline q is given in the edge frame like the supports. Patch load: element integration over the part of each element inside the patch. Tests: total force equals q x loaded length, same result as the grid mesh far from the cutout, Kt of a hole under an edge load equals the existing point-force rows | S-M | B2, B3 | found by the user on 2026-11-03 (V-notch, exact mesh, edge load on the right); workaround today: exact mesh off (grid mesh) |

## Phase C - ANSYS-like visualisation (U)
| ID | Item | Cost | Depends on | Notes |
|---|---|---|---|---|
| C1 | DONE. z axis always vertical; true deformed shape with scale factor and undeformed-edge overlay; field as colour; discrete contour bands, legend, min/max markers (keep the height-map as an option) | M | - | |
| C2 | DONE (plate/plateSolid, plateFieldAtZ; 3D view 'Real thickness (layers)'). Real thickness: extrude through the thickness, per-ply layers coloured by ply, angle or field value at a chosen z, thickness exaggeration, section cuts | M-L | C1 | |
| C3 | DONE (plate/plateAnimFrames, plateAtStep, utils/animWrite; Play, Stop, Export GIF / MP4 in the 3D view; time history still needs E7). Animation: mode shapes (oscillating cycle), buckling modes, load-step ramp, export GIF / MP4 (VideoWriter) | M | C1 | time history needs E7 |
| C4 | DONE. Probe: value at (x, y) and line (path) plots (A) | S-M | - | needed to compare with sensors |
| C5 | DONE (plate/plateQuery, plateWorst, plateClipMask; query click mode, worst-element list in the plate report, cut in every 3D view, view presets). Result viewer features: nodal / element solution queries, worst-element list, clipping planes, view presets (A) | M | C1 | |

## Phase D - Sandwich laminates (U): foams and other light materials in contact with laminates
| ID | Item | Cost | Depends on | Notes |
|---|---|---|---|---|
| D1 | DONE (8 cores from data sheets, film adhesive). Core materials in the library: foams (PVC, PMI, PET), honeycomb, balsa, other light fillers: E3, G13, G23, density, core shear and compression strengths, thermal data | S | A1 | typical values with sources, replaceable |
| D2 | DONE (core = material with Ez > 0; film adhesive is an ordinary layer). Layer type "core" (and adhesive film) in the layer table, any stacking of laminates and cores; shear stiffness integrated through the thickness; shear correction suited to sandwich | M | A1, D1 | core shear governs deflection |
| D3 | DONE (wrinkling, intracell, crimping, core shear, crushing; debonding by the delamination index; dimpling formula of Hexcel). Sandwich failure modes: face rupture/yield, core shear, face wrinkling, intracell dimpling, indentation, face-core debonding, thermal mismatch | M-L | D2 | closed-form formulas first |
| D4 | DONE: 3-D solutions (Pagano, Zenkour), Allen beam, 28 beam tests (Steeves and Fleck 2004), one wrinkling test (Norris via Yu and Nakhla). Validation: sandwich beam bending and shear (Allen), wrinkling formulas, published tests | M | A2 | |
| D5 | DONE, stages 1-3 (stage 3: plate theory choice in the GUI, report and trust notes; stage 2: RZT plate element, 7 DOF per node, linear static, grid mesh; Pagano sandwich w a/h = 4 0.7 percent, sxx a/h = 10 0.4 percent). STAGE 1: closed-form refined zigzag theory, RZT: gate passed, sandwich sxx a/h = 10 from 14.1 to 0.3 percent, w a/h = 4 from 3.4 to 0.6 percent; cross-ply w a/h = 10 from 12.5 to 2.0 percent). Not covered: RZT for natural frequencies, buckling, large deflection and the quadrilateral meshes. Refined theory for thick sandwiches (zigzag / layerwise) as accuracy option | XL | D2 | only if FSDT with sandwich shear correction misses the accuracy targets |

## Phase E - Physics extensions
| ID | Item | Cost | Depends on | Notes |
|---|---|---|---|---|
| E1 | DONE (Nuismer and Whitney tests; delamination-dominated laminates are outside it). Notched / open-hole strength: Whitney-Nuismer point-stress and average-stress criteria (A) | M | A3 | |
| E2 | DONE for laminates (WWFE tubes; report only, not plates or sandwich). Progressive damage and last-ply failure (ply discount), ultimate load, knee point (A) | L | - | good for fibre-dominated tension; +-55 needs E3 |
| E3 | DONE (Soden 1998 curves of the four WWFE laminae; laminate analysis and ply discount, not the plate solver; +-55 tubes 66 -> 58 percent mean error). Nonlinear in-plane shear (Ramberg-Osgood) for +-45 tests (A) | M | - | the +-55 error is the ply discount: needs a crack model |
| E4 | DONE. Geometric nonlinearity (large deflection) (A) | L | - | |
| E5 | DONE: stage A steady temperature gradient (k3 per material; degradation at the hottest face), stage B transient moisture diffusion (Fick, checked against Shen and Springer 1976; D3, Mm user input except T300/Fiberite 1034). Through-thickness temperature gradients; transient moisture diffusion (A) | M-L | - | |
| E6 | DONE (quasi-3-D strip under Nx and the environment; checked against Pipes and Pagano 1970, Pagano and Pipes 1971, Kim and Soni 1984 for n = 1 laminates). Free-edge interlaminar stresses with a refined local model (A) | L | B1 | |
| E7 | DONE (linear, grid mesh; Newmark average acceleration; Play shows the history; checked against exact one-mode results and Khdeir and Reddy 1989). Transient dynamics (Newmark time integration) for time-history playback, ANSYS-like (U via C3) | L | C3 | |
| E8 | DONE (K, n columns in the material table and library; fit tool from a pasted curve or a +-45 test, two-point law, least squares; K, n from NCAMP / CMH-17 shear strengths; checked against Ramberg-Osgood TN 902, Hahn-Tsai 1973, Soden 1998, Van Paepegem 2006). User-entered nonlinear shear law: Ramberg-Osgood K, n per material in the material table (and the library), so any material can use E3, not only the four with measured curves (Soden 1998); fit tool from a pasted +-45 test curve | S-M | E3 | E3 limit: today a name lookup (3501, 914, MY750, LY556) |
| E9 | DONE (secant ply shear moduli per element, load steps, element ABD and secant Qbar in the recovery, first-ply failure load from the load history; checked against cltSecant and the Hahn 1973 closed forms in uniform states and an integrated strip, BI1-BI9, G91-G92; left for later X43-X47). Nonlinear in-plane shear in the plate solver: secant (or tangent) ply shear modulus per element, iterated with the load like the large-deflection path; failure indices and the trust notes follow | M-L | E3 | E3 limit: the plate solver keeps linear shear |

## Phase F - Productivity and quality (A)
| ID | Item | Cost | Notes |
|---|---|---|---|
| F1 | DONE (Export report: Word, PDF or text; page 1 = model fingerprint: input SHA-256, program version, MATLAB, date, key results, note; report sections as headings, tables in a fixed-width font, every plot with its title). Report export (Word / PDF) with model fingerprint | M | MATLAB Report Generator; without it the report is saved as text |
| F2 | DONE: STAGES A, B, C (C basis values from test data, CMH-17 single sample, checked against the STAT17 example, NCAMP, Natrella, Stephens; batch run of model files; A parametric study and sensitivity; B Monte Carlo of the laminate, checked against Philippidis and Lekou 1998, Frangopol and Recek 2003, CMH-17 ranks). Batch and parametric studies, sensitivity, Monte Carlo, B-basis allowables. Stages: A parametric study and sensitivity; B Monte Carlo; C B-basis from test data (CMH-17) and batch runs | M-L | papers supplied: CMH-17 Vol. 1 (2022), Natrella 1963, Stephens 1974, NCAMP NCP-RP-2009-028 Rev B (Hexcel 8552 IM7) |
| F3 | DONE (exact branch and bound over symmetric stacks 0_2, +-45, 90_2 or +-theta; buckling, first-ply failure, both, fewest plies; several load sets; rules: contiguity, 10 %, +-45 outside, no 0/90 contact, max share; the result is a proven optimum or reports its upper bound; checked against Soremekun et al. 2001 and Le Riche and Haftka 1995). Layup optimisation with manufacturing rules | M-L | |
| F4 | DONE: STAGES A, B, C (A CSV import / export with mean, SD, n, source; units; environments; user library; B-basis from mean, SD, n; Monte Carlo inputs from the SDs. B correlated Monte Carlo inputs, Gaussian copula (X27). C NCAMP reports and CMH-17 Vol. 2 tables from PDF, checked against the documents' own tables and each other). Material import from CSV with mean, SD and source | S-M | CMH-17 Vol. 2 (2018) supplied; no sample CSV from the user (format from NCAMP / CMH-17 tables) |
| F5 | DONE. git repository, semantic versions, one command `runAll` (validation, dependency check, smoke test) | S | devtools/pkgtool.py already provides the static checks |
| F6 | DONE. MATLAB MCP connection so the assistant can run tests directly | S (user side) | removes most of the manual loop |

## Future possibilities (skipped or left undone in finished items; the user chooses when)
| ID | Possibility | From | Notes |
|---|---|---|---|
| X1 | DONE sprint 8. Stage A (failure/puckIFF, failure/puckDamage: Puck modes A / B / C, self-controlled degradation, closed cracks keep E2; +-55 internal-pressure tubes 66 -> 23 percent, rows AK20-AK27; the external-pressure tubes are worse, 21 -> 27 percent). Stage B (failure/inSituStrength, option insitu of both damage models, rows AK28-AK35: first crack of the (0/90) coupon 43 -> 123 MPa against 117.5 observed; final failure of the tube sets not improved with Puck, improved on four of five sets with the ply discount). Leftovers: X56, X57. Crack model for matrix-dominated laminates: shear cracks closed under transverse compression, in-situ ply strengths | E2, E3 | +-55 tubes still 58 percent mean error of the ultimate; papers: Puck and Schuermann, Dvorak and Laws (in-situ) |
| X2 | RZT for natural frequencies, buckling and large deflection | D5 | refused today (plateSolve:theory) |
| X3 | RZT on the exact hole / notch mesh and the four-sided plate (quadrilateral element) | D5 | |
| X4 | RZT: a support point that is not a mesh node also holds the zigzag amplitudes | D5 | shortcut today; supports along mesh lines are exact |
| X5 | Error indicator with the zigzag gradients and the transverse shear | B6, D5 | the error-target mesh still converges (AS2) |
| X6 | Error-target mesh for large deflection and eigenvalue analyses (own rounds) | B6 | rounds are linear static today |
| X7 | Mesh advisor on the exact hole / notch mesh and the four-sided plate; grading toward simply supported edges and patch-load edges | B6 | |
| X8 | Edge-frame (normal / tangential) line loads on inclined sides of the four-sided plate | B8 | plate axes only today |
| X9 | Per-ply degradation with a temperature gradient or a moisture profile (each ply at its own T, M) | E5 | the hottest face / wettest point is used for every ply today |
| X10 | Transient heat conduction through the thickness | E5 | steady state only |
| X11 | Time-varying environment (temperature and humidity cycles, drying and wetting sequences), non-uniform initial moisture, water immersion option | E5 | constant exposure today |
| X12 | Library data for D3, Mm and k3 beyond T300 / Fiberite 1034 | E5 | user input (NOT VALIDATED) today |
| X13 | Section cuts at any angle in the real-thickness view; camera position saved with the model | C2, C5 | cuts along x or y only |
| X14 | Automated check of the fixed axes during animation playback | C3 | screenshot only |
| X15 | PARTLY DONE sprint 8 (core/edgeDelamOnset, O'Brien's energy criterion, rows AW11-AW16: the thick [(+-30)n/90]s laminates go from 45 % low to 21 % high; [0/+-45/90_3]s stays 22 % low, still open: try curing-stress energy, a mode-dependent Gc, transverse cracks in the 90 block). Delamination onset of thicker laminates: Kim and Soni's [(+-30)n/90]s, [0/+-45/90n]s with n > 1 are predicted 20-45 percent too low by the quasi-3-D model with a one-ply average; try their global-local model, an averaging length that scales with the sublaminate, or a fracture-mechanics criterion (O'Brien) | E6 | papers: O'Brien 1982 (strain energy release rate for edge delamination) |
| X16 | Free edge under bending and twisting (moments), Ny and Nxy, and curved free edges (holes) | E6 | Nx and the environment only today |
| X17 | Delamination growth after onset | E6 | |
| X18 | CLOSED for the code, sprint 8 (Reddy 1983 Table III reproduced: peaks within 1.2 %, rows AX11-AX14; that paper has no such case, so the figure difference itself stays unexplained). Khdeir and Reddy 1989 period: our exact FSDT and the elements give 1.34 ms, their Fig. 1(a) about 1.23 ms with the same static level; check their mass density units (lb/in^3) or ask for their table values | E7 | open question |
| X19 | Transient analysis with large deflection, RZT, the exact hole / notch mesh and the four-sided plate | E7 | refused today |
| X20 | Impact and contact (impactor model), explicit time integration for very short pulses, transient thermal loads, load histories per load (today one history scales all loads) | E7 | |
| X21 | git commit id (or a hash of the program files) in the report fingerprint, so a report names the exact code that produced it | F1 | today: version number only; outside a git checkout there is no commit id |
| X22 | Report template: company logo, title page, page header and footer, editable styles (a .dotx / PDF template) | F1 | today: the Report Generator default styles |
| X23 | Choose which plots go into the report (today every plot that has content; plots that cannot be drawn are left out) | F1 | |
| X24 | Locked or signed PDF for formal records | F1 | |
| X25 | HIGH PRIORITY. Monte Carlo of the plate (random properties through plateSolve: deflection, failure index, buckling load), with a cheaper surrogate if needed | F2 | user asked to rank the F2 leftovers high (2026-11-04) |
| X26 | HIGH PRIORITY. CMH-17 pooling across batches and environments (ANOVA, modified CV, equality of variances), not only single-sample basis values | F2 | CMH-17 Vol. 1 Ch. 8 supplied |
| X27 | DONE in F4 stage B (correlation matrix, Gaussian copula; checked against the closed form for normal strength and load). HIGH PRIORITY. Correlated random inputs (e.g. E1 with Xt, fibre volume fraction driving several properties, Nx with Ny) in the Monte Carlo | F2 | Frangopol and Recek 2003 Figs 7-9 show that correlation changes the probability of failure; stage B draws independent inputs |
| X28 | HIGH PRIORITY. Reliability methods FORM / SORM (reliability index, design point) as a fast alternative to Monte Carlo at small failure probabilities | F2 | |
| X29 | HIGH PRIORITY. Design of experiments and response surfaces (two or more inputs varied together, interaction effects) | F2 | stage A varies one input at a time |
| X30 | Monte Carlo summary (probability of failure, basis values, drivers, the curve) in the Word / PDF report; Monte Carlo basis values below 29 samples (Hanson-Koopmans, now in study/basisValues) | F2 | low priority |
| X31 | Three-parameter Weibull for basis values; basis-value block in the Word / PDF report; basis values written into the material library (with F4) | F2 | low priority |
| X32 | Layup optimisation on the FE plate model (other supports, holes, D16 / D26 included) and with shear Nxy in buckling (Jing et al. 2015 Eqs. 12-14, supplied) | F3 | closed form today: simply supported, Nx and Ny |
| X33 | Layup optimisation: continuous angles / lamination parameters, ply drops and variable thickness, multi-objective (Pareto) results, weight or cost with sandwich cores, moments as loads; a genetic algorithm only if exact search becomes too slow for very thick laminates | F3 | |
| X34 | Layup optimisation with bending moments as loads and with unsymmetric or unbalanced layups (single-ply genes), as the user's LaminateOptimizer.m allows; needs a bound for position-dependent failure | F3 | today refused (moments) or excluded (unbalanced stacks) |
| X35 | Material tables from documents, more: ply thickness, density and fibre volume from the table headers into the library; laminate (non-lamina) data; batch-level data for pooling (with X26); other report layouts (older NIAR / AGATE reports, supplier data sheets); a search box in the material picker | F4 | stage C reads NCAMP statistics tables and CMH-17 Vol. 2 data tables |
| X36 | Correlated inputs, more: Nataf adjustment so the linear correlation of non-normal inputs equals the requested value (today rho applies to the normal scores, Gaussian copula); correlations estimated from paired test data; fibre volume fraction as one driver of several properties (micromechanics) | F4 | stage B: user-given correlation matrix |
| X37 | Edit or delete materials of the user library from the GUI (today: overwrite by saving a material with the same name, or edit the CSV file) | F4 | |
| X38 | Other shear laws: Hahn-Tsai with more terms, tanh, the Van Paepegem et al. 2006 damage and permanent-strain model (Part II Table 1, supplied); toe correction at the origin of test curves (ASTM D3518 chord modulus); several curves fitted together (environments, batches) | E8 | Ramberg-Osgood with G fixed misses the Van Paepegem glass/epoxy curve by 5 MPa (toe, plateau) |
| X39 | Shear law per environment (K, n degraded with temperature and moisture like G12); unloading and permanent shear strain in the progressive damage | E8 | today K, n are the same at every environment; G12 follows the environment |
| X40 | Split the GUI functions still at complexity 10 to 18 (drawSolid 18, drawDeformed 17, playAnim 16, fitShearGui 15, showConvergence 13, runLayupOpt 12, updateMeshInfo, applyPreset 11, solvePlate, readFail, fillFailTab, drawFailEnvelope, computeFreeEdge 10) when they are next touched | review 2026-11-05, finding 4 | the review fix split every function above 20 and every function it touched; these were not touched |
| X41 | Preallocate the loops that carry %#ok<AGROW> (109 in product code) where the size is known in advance | review 2026-11-05, finding 9 | kept: almost all build report lines or small lists (< 100 items) where preallocation adds code without a measurable gain; the profiler shows none of them as a hotspot |
| X42 | Replace inv(A)*b by A\b in plateQuadB (Jacobian) and plateErrorIndicator (compliance) | review 2026-11-05, finding 9 | kept with a stated suppression: the inverse is reused, and A\b changes the results in the last digits (every pinned value would move); worth doing together with a re-pinning of the golden values |
| X43 | Nonlinear in-plane shear together with large deflection (a combined tangent in plateNLSolve) | E9 | refused today with a message |
| X44 | Nonlinear in-plane shear on the quadrilateral, mapped hole / notch and four-sided meshes (plateSolveQ) | E9 | refused today with a message |
| X45 | Buckling and natural frequencies at the secant / tangent stiffness of a preload; check: Hahn 1973 (+-45 plate, a/b = 0.5, b/t = 40: 4.8 % lower, no change for integer a/b) | E9 | today they use the initial stiffness and say so |
| X46 | Interlaminar shear with the gradient of the secant ply modulus (today the element's secant Qbar times the strain gradient) | E9 | indicative values, as before |
| X47 | Unloading, permanent shear strain and non-proportional load paths in the plate (deformation theory today; with X39) | E9 | the report states proportional loading |
| X48 | Curved plate outlines (not only the circular hole of B3): isoparametric edges or a mapped mesh to a curved boundary | B2 | the four-sided outline has straight edges |
| X49 | DONE at solver level, sprint 8 (plate/plateEigQ on 4-node, 9-node and triangle meshes, rows BM1-BM10; the GUI still offers static analysis only on these meshes: with X51). Frequencies and buckling on the quadrilateral meshes (4- and 9-node: mass and geometric matrices); check: Ochoa and Reddy 1992 Tables 3.7-3, 3.7-4 (data in benchmarks/mitc9.source.txt references) | B5 | the hole / notch / four-sided meshes are static only and say so |
| X50 | Large deflection on 9-node meshes (von Karman terms of the MITC9 element); 8-node serendipity (Q8) variant; mid-side nodes on the exact hole circle instead of the chord (with X48) | B5 | 9-node meshes refuse large deflection with a message; mid-side nodes lie on the straight chords |
| X51 | GUI 'free outline (triangle mesh)': polygon vertex table and hole polygons -> plateTriMesh -> plateSolveQ, element choice, saved in the model; the plots, probe (plateProbeQ is bilinear on quadrilaterals) and accuracy report (aqMesh aspect ratio) made triangle-aware | B4 | triangle meshes are reachable from code and validation only (plateTriMesh + plateSolveQ) |
| X52 | DONE at solver level, sprint 8 (plate/plateSPR, plate/plateErrorQ, rows BN1-BN6: effectivity 0.91 to 0.99). OPEN: the smoothed values in the plots and the probe of the GUI (today elem2node averaging), sampling at the 2 x 2 Gauss points for 9-node meshes, leaving out elements at singular points as plateErrorIndicator does, mesh advisor on general meshes from this estimate (with X7, X53). Nodal smoothing of stresses by superconvergent patch recovery (Zienkiewicz and Zhu 1992, supplied) on triangle and quadrilateral meshes, and an error estimate from it | B4 | element-centre values and the least-squares gradient operator |
| X53 | Mesh advisor level 3 (true local refinement) on triangle meshes: plateTriMesh with a size function from the error indicator | B4, B6 | B6 levels 1-2 on the rectangular grid |
| X54 | DONE at solver level, sprint 8 (m.plus = true; rows BK13-BK22: 0.75 % at a/16 for a/h = 1000; GUI choice with X51). MITC3+ (cubic bubble for the rotations, Lee, Lee and Bathe 2014, doi:10.1016/j.compstruc.2014.02.005) for better thin-plate accuracy on coarse triangle meshes | B4 | MITC3 is stiff on coarse thin meshes (9.5 % at a/16 for a/h = 1000, 1.3 % at a/32; mitc3.source.txt) |
| X55 | Edge delamination onset strain (edgeDelamOnset) in the GUI free-edge tab and in the report, with the interface chosen from the free-edge stresses; energy of the curing stresses in G; mode-dependent Gc (O'Brien's later mixed-mode work) | X15 | solver level and validation only today; one Gc, no residual stresses |
| X56 | PARTLY DONE sprint 8: Puck p+ / p- are material properties (schema, library, material table, CSV), the laminate report and so the GUI report tab show the Puck damage block (rows AK36-AK40, G1c). OPEN: Puck as a selectable ply criterion in the failure table, the envelopes and the plate (the result arrays hold six criteria everywhere); in-situ strengths in the report (need beta in the library, X57) | X1 | the block uses the unidirectional strengths |
| X57 | In-situ strengths, left out of stage B: Chang and Chen's (0n/90n)s shear tests (Camanho 2006 Section 6, need his residual-stress correction), in-situ strengths in the first-ply criteria of failCalc and in the GUI, toughness and beta in the material library (today given per call; beta fitted in the validation). Puck model, left out of stage A: weakening of the fracture resistance by the fibre stress (1 - s1/s1D), fibre-stress magnification in the fibre criterion, nonlinear shear before cracking (shearLaw) inside puckDamage, the stress-strain curves of the +-55 tubes against the WWFE curves; the external-pressure thick tubes end at the wedge warning at first cracking (0.47 to 0.62 of the test) | X1 | benchmarks/puck.source.txt |

## Papers to obtain (the user is trying to get them; put them in validation/benchmarks/sources/ under the suggested file name, then the listed check is added)
| Paper | Suggested file name | For | What it would add |
|---|---|---|---|
| (none open on 2026-11-11: every paper asked for arrived and is used; the next plan lists new ones) | | | |

## Open questions (all closed 2026-11-10)
1. ANSYS-like interpretation (including time-history playback): settled by building it (phases A-F; transient playback in E7).
2. First benchmark cases: settled; every roadmap step carries its published checks (validation/benchmarks/*.source.txt).
3. Order of the sprints: settled; sprints 1-7 done in the order of the CHANGELOG. Next work is chosen from "Future possibilities".
