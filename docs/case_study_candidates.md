# Case study candidates for the presentation (not yet in the repository)

Prepared 2026-12-10 by web search. Status words: VERIFIED = DOI / report number and the stated content seen on the publisher, PMC or NTL page (or the PDF text); UNREAD = citation confirmed by search, content of the tables not read (scanned PDF or paywall), so inputs must be checked in the PDF before any work.
Skipped as already cited: everything in validation/benchmarks, WWFE, Pagano, Pipes-Pagano, Leissa, Kam, Hu, Lin, Reddy, Huang, Nagaya, Liew, Lam, Wang-Crossman, O'Brien, Peterson.

## Gap found for the user's example (six round holes, in-plane shear)
No open paper with a laminate plate with several round holes under shear AND full data was found. The ASTM D4255 two-rail specimen (the six-bolt-hole one) is a standard, not a paper. Closest open sources: C1 (notched shear, FAA), C2 (multi-hole, tension / compression), C7 (large hole). A multi-hole shear model (several cutouts on the standard grid, edge in-plane shear load) is best shown as a tool demonstration cross-checked against C1 / C2 trends, and labelled "no published reference".

## C1. V-notched rail shear specimen (notches under shear, measured shear modulus / strength)
- Adams, Moriarty, Gallegos, Adams, "Development and Evaluation of the V-Notched Rail Shear Test for Composite Laminates", DOT/FAA/AR-03/63, Sept 2003. https://rosap.ntl.bts.gov/view/dot/94486/dot_94486_DS1.pdf (title and authors VERIFIED from the PDF; the rest UNREAD). Open access: yes.
- Reproduce: FE shear-stress distribution between the notches for the notch angles / depths studied and the measured G12 (tables of the report; check numbers).
- Inputs: geometry and ply data expected in the report (UNREAD, confirm). Missing: fixture loading is by rails (clamp friction), needs a modelling choice (edge shear line load on the two long edges).
- Tool: plate FE, four-sided or polygon outline with V-notch cutouts, in-plane edge shear load; GUI Plate > outline / cutouts > loads (edge, in-plane shear).
- Difficulty: medium (load introduction). Match: central-section shear stress / average within 5-10 %, nonuniformity factor trend (notch angle ordering) correct.

## C2. Two-hole and one-hole compression of T800/924C (open-hole compression, strength field)
- Alharthi, Abdellah, "Stress Analysis and Strength Prediction of Carbon Fiber Composite Laminates with Multiple Holes Using Cohesive Zone Models", Polymers 17(1), 124 (2025), doi:10.3390/polym17010124. CC BY, open: yes. VERIFIED.
- Experimental data quoted from Soutis and Fleck, "Static compression failure of carbon fibre T800/924C composite plate with a single hole", J. Compos. Mater. 24(5), 536-558 (1990), doi:10.1177/002199839002400505 (paywalled; the open paper gives Figs 6, 8, 9 and Tables 3-4 with the numbers).
- Reproduce: nominal strength vs hole diameter (d = 5, 7, 10, 15 mm, plate width 50 mm), and for two holes (transverse / longitudinal pair, a/d 1.5 to 3.5): Tables 3 and 4 strengths, Fig. 10 stress relief up to 17 %.
- Inputs: layup [(+-45/0_2)_3]s, thickness 3.1 mm, E1 161, E2 9.25, G12 6, nu12 0.34 GPa (Table 1), strengths (Table 2; X_T 1615 is a typo; X_C 63 MPa is doubtful, check against Soutis). Layup text is inconsistent (24 vs 48 plies), ply thickness not stated (0.13 mm).
- Tool: plate FE with several cutouts, in-plane edge load, stress around holes, then point-stress / average-stress (Whitney-Nuismer, E1) or Hashin first-ply; GUI Plate > cutouts > in-plane load.
- Difficulty: medium. Match: stress concentration ratio of two holes vs one hole (trend and 17 % relief, within 5 points); notched strength with point-stress criterion within 15 % of Table 3 / 4.

## C3. Buckling and postbuckling of graphite-epoxy square plates with a circular cutout, measured loads
- Nemeth, "Buckling and Postbuckling Behavior of Square Compression-Loaded Graphite-Epoxy Plates With Circular Cutouts", NASA TP-3007, Aug 1990. https://ntrs.nasa.gov/api/citations/19900016761/downloads/19900016761.pdf (scanned image PDF, needs OCR). Open: yes. UNREAD (a 1992 NASA conference abstract, ntrs 19920023343, says (0/10)s, (90/10)s and (0/90)5s plates plus aluminium).
- Reproduce: measured buckling loads vs cutout ratio d/W (report tables and figures; check numbers).
- Inputs: probably plate size, layups, ply properties and clamped-unloaded-edge fixture are in the report (UNREAD). Companion: NASA TP-3024 (isotropic plates with circular, square, elliptical cutouts, same fixture, https://ntrs.nasa.gov/api/citations/19900019543/downloads/19900019543.pdf) gives an easy isotropic first check of the fixture model.
- Tool: plate buckling with hole (exact mapped mesh, or the cutout grid), compression edge load, supports on edges; GUI Plate > buckling.
- Difficulty: medium (boundary conditions: loaded edges clamped, side edges knife-edge). Match: buckling load within 10 % of test, ordering with d/W correct.

## C4. Measured natural frequencies of CFRP plates (modal test), two orientations
- Vignjevic, Djordjevic, de Caceres Prieto, Filipovic, Jovicic, Jovicic, "Natural Frequency and Damping Characterisation of Aerospace Grade Composite Plates", Vibration 8(4), 72 (2025), doi:10.3390/vibration8040072. CC BY, open: yes. VERIFIED.
- Reproduce: Table 4 (orientation 1: 397.4, 1056.5, 1249.1, 1316 Hz) and Table 5 (orientation 2: 453.7, 1094.2, 1250.9, 1318.1 Hz); their FEM in Table A1.
- Inputs: 24 plies, 4.6 mm, balanced, not symmetric; E11 139 (tension) / 117 (compression), E22 8.72, G12 5.4 GPa, nu12 0.3, density 1650 kg/m3, clamp depth 20 mm. Missing here: side length and the exact stacking sequence (read Section 2.1 of the PDF), E1 tension / compression difference (use a mean, say so).
- Tool: plate FE natural frequencies, clamped-free (clamp edge fixed; clamp depth as free length reduction); a non-symmetric laminate exercises B-matrix coupling. GUI Plate > frequencies.
- Difficulty: easy to medium. Match: first four frequencies within 10 %; the orientation change (+14 % in mode 1) reproduced in sign and size.
- Older classic: Crawley, "The Natural Modes of Graphite/Epoxy Cantilever Plates and Shells", J. Compos. Mater. 13(3), 195-205 (1979), doi:10.1177/002199837901300302; thesis free at https://dspace.mit.edu/handle/1721.1/16263 (UNREAD; 8-ply plates, several aspect ratios and ply angles).

## C5. Perforated laminates with large circular openings in tension, with nonlinear shear (Ramberg-Osgood)
- Wu, Yang, Lei, "Progressive failure analysis of perforated composite laminates considering nonlinear shear effect", Sci. Rep. 13, 22375 (2023), doi:10.1038/s41598-023-49823-6. CC BY, open: yes. VERIFIED.
- Reproduce: test ultimate loads, Table 9 [0/90_5], Table 10 [0_10], Table 11 [+-45_5] (D = 100, 80, 60 mm in a 240 x 160 x 1.58 mm plate); Table 5 reference T300/1034-C coupon 21.61 kN.
- Inputs: E11 127.7, E22 9.67, G12 6.5 GPa, nu12 0.3, X_T 1528.7, X_C 764.3, Y_T 36, Y_C 160.3, S12 98 MPa (Tables 7-8). Missing: ply thickness, numerical Ramberg-Osgood G0, tau0, n for this material (not given; taken from a T800/924C curve), load is a clamped-end displacement. Original tests are from a Chinese reference (Jianlin et al. 2016), not obtainable here.
- Tool: plate first-ply failure with hole, in-plane tension, nonlinear shear K, n; progressive damage in the laminate. GUI Plate > hole > in-plane load, Material > nonlinear shear.
- Difficulty: medium-hard (ultimate load needs progressive damage, first-ply gives a lower bound). Match: first-ply / ultimate ratio plausible, trend with D and layup ordering correct; ultimate within 20 %. The [+-45] rows test the nonlinear shear option.

## C6. Layup optimisation benchmark, buckling-loaded plate (genetic algorithm)
- Le Riche, Haftka, "Optimization of laminate stacking sequence for buckling load maximization by genetic algorithm", AIAA J. 31(5), 951-956 (1993), doi:10.2514/3.11710 (paywalled; AIAA paper 92-2314 and NASA NTRS 19920051915 carry the work). UNREAD. Note: layupopt.source.txt says the 1993 paper "was not available; its problem is restated" in another reference, so only the original tables are new.
- Reproduce: optimum stacking sequence and buckling load factor of the graphite-epoxy plate loaded in Nx, Ny with several aspect ratios (tables of the paper).
- Inputs: plate and loads are in the paper (UNREAD). Tool: study > layup optimisation (buckling). Difficulty: easy (the branch-and-bound search already exists). Match: same optimum sequence or the same buckling factor within 1 %.

## C7. Shear-loaded cutout, hybrid CFRP-GFRP (experiment plus FE) and multi-hole shear (Iosipescu)
- Bahrami, Worrall, Watts, Oldfield, Ogin, Kazilas, "Strain distributions for tensile and shear loading around multiple holes in a thermoplastic composite introduced by thermally assisted piercing", Adv. Manuf. Polym. Compos. Sci. (2026), doi:10.1080/20550340.2026.2619999, CC BY (DOI and abstract only from search; the paper itself UNREAD). Cross-ply carbon / PA12 16-ply, 2 mm holes at 15 mm spacing, Iosipescu shear and open-hole tension with DIC strain fields. Reproduce: strain field between in-line holes (FE strain along the hole row, shear loading). Tool: cutouts on the standard grid with edge shear. Difficulty: hard (the Iosipescu fixture and material data completeness unknown). This is the nearest published "several holes under shear" case.

## Ranked top 5 for a 2-hour effort
1. C4 (modal test, open, all inputs in the paper except side length and stacking, one table of four frequencies).
2. C2 (open-hole / two-hole compression: one hole is the standard Whitney-Nuismer case, two-hole relief is a new feature).
3. C1 (notched shear specimen, free report, shows edge shear plus V-notch; closest to the fixture example).
4. C3 (buckling with cutout, measured loads; needs OCR of the scanned PDF before starting).
5. C5 (large holes, nonlinear shear, open; hard but visually attractive; use first-ply lower bound and trends).
C6 and C7 stay as reserves (C6 only if the original paper can be obtained; C7 needs a full read first).

## PDFs to download (suggested names, into validation/benchmarks/sources/)
- vignjevic-2025-natural-frequency-damping-composite-plates.pdf (C4, MDPI, free)
- alharthi-abdellah-2025-multiple-holes-cohesive-zone.pdf (C2, MDPI / PMC, free)
- soutis-fleck-1990-t800-924c-single-hole-compression.pdf (C2, paywalled: only if the user has access)
- adams-2003-faa-ar-03-63-v-notched-rail-shear.pdf (C1, free)
- nemeth-1990-nasa-tp-3007-graphite-epoxy-circular-cutouts.pdf and nemeth-1990-nasa-tp-3024-isotropic-cutouts.pdf (C3, free, NTRS)
- wu-2023-sci-rep-perforated-laminates-nonlinear-shear.pdf (C5, free)
- crawley-1978-mit-thesis-graphite-epoxy-cantilever-plates.pdf (C4 option, free, MIT DSpace)
- leriche-haftka-1993-aiaa-stacking-sequence-buckling-ga.pdf (C6, paywalled)
- bahrami-2026-multiple-holes-thermoplastic-iosipescu.pdf (C7, free)
