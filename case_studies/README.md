# Case studies (for a live demonstration)

Open a file with `CLT_Laminate_Analyzer`, then **File > Open model...**. The status line says whether the saved laminate results
reproduce. Press the button named in the file's note (Results > Plate shows the report, the mode table and the field maps).
All files were written by the program's own File > Save model and hold a solved plate. The .mat files stay local (.gitignore, user decision 2026-12-10): a fresh clone has only this README. Figures: docs/presentation/ (local too).

| File | Source | Press | Reference | This tool |
|---|---|---|---|---|
| crawley1979_76x76_*.mat, crawley1979_152x76_*.mat (6 plates) | Crawley 1979, J. Compos. Mater. 13, 195-205: AS/3501-6 cantilever plates, measured modes | Natural frequencies | 30 measured frequencies (Tables 3, 4) | mean error 7.3 % (Crawley's own FE 8.4 %); e.g. [+-45/-+45]s 152 x 76: 31.3 / 185.8 / 214 Hz measured, 31.9 / 191.1 / 226.9 Hz computed |
| nemeth1990_<laminate>_d<d/W>.mat (14 plates) | Nemeth 1990, NASA TP-3007: buckling of plates with a central hole, axial compression | Buckling load factor (P = factor x 10 N/mm x 241.3 mm) | 39 measured buckling loads | no / small holes within 5-20 %; large holes (d/W >= 0.5) up to 44 % low with the uniform edge load |
| nemeth1990_<laminate>_d<d/W>_rigid.mat (7 plates, d/W >= 0.5) | as above, loaded by a rigid platen (support row Rigid edge (prescribed u, v), u0 = -1 mm, v held; ROADMAP X96) | Buckling load factor (P = factor x platen force, Results > Plate reactions) | measured buckling loads | mean error 28.9 % (uniform load) -> 5.8 % (rigid platen); see the table below |
| adams2003_vrail_1/2/6.mat ([0]16, [0/90]4S, [+-45]4S) | Adams et al. 2003, FAA DOT/FAA/AR-03/63: V-notched rail shear, AS4/3501-6 | Solve | G 6.6 / 6.1 GPa, strengths 121 / 136 / 530 MPa | CLT Gxy equals the report's CLT (6.07, 21.35, 36.63 GPa); apparent gauge modulus 7.5 / 6.6 GPa (rigid rails idealised as a uniform edge load); first-ply failure at the notch root is a lower bound (38 / 75 / 244 MPa) |
| adams2003_vrail_1/2/6_rigid.mat | as above, the moving rail rigid (v0 = 0.05 mm, u held; ROADMAP X96) | Solve | G 6.6 / 6.1 GPa | apparent gauge modulus 7.28 / 6.62 / 38.03 GPa: rigid rails change it by -2.5 / 0 / +2.5 %, so the 9-23 % excess has another cause (ROADMAP X98: modelled 28 mm width, gauge area) |
| sixhole_shear_plain.mat, sixhole_shear_6holes.mat | capability demo, no published reference | Solve, Buckling load factor | (closed form for the plain panel without D16 / D26: 6.05 N/mm) | plain 5.01 N/mm (bend-twist coupling); six holes 3.67 N/mm (-27 %), peak shear flow 2.6 x, first-ply load factor 20.3 -> 6.3 |

Ply data come from each paper (Crawley App. B; Nemeth p. 2; Adams Table 2). Not given and assumed: G23 = E2 / 2.8 (Crawley, Nemeth);
Adams ply strengths from the library row AS4/3501-6 (WWFE-I, Soden et al. 1998). Adams test section modelled 28 mm wide instead of
25.4 mm (the solver needs room beside the 90 deg notch mouth).

## Nemeth 1990 with a rigid platen (ROADMAP X96)

Same models; the 10 N/mm edge load replaced by a rigid platen on the loaded edge (left edge fixed, right edge clamped + rigid u0 = -1 mm, v held). P [lb] = buckling factor x platen force.

| Plate | d/W | Measured | Uniform edge load | Rigid platen |
|---|---|---|---|---|
| A aluminium | 0 | 1872 | 1832 (-2.2 %) | 1791 (-4.3 %) |
| A aluminium | 0.60 | 1995 | 1483 (-25.7 %) | 1853 (-7.1 %) |
| B [0_10]s | 0 | 9256 | 8400 (-9.2 %) | 8350 (-9.8 %) |
| B [0_10]s | 0.66 | 6158 | 3437 (-44.2 %) | 6238 (+1.3 %) |
| C [90_10]s | 0 | 2292 | 2379 (+3.8 %) | 2376 (+3.7 %) |
| C [90_10]s | 0.66 | 1868 | 1726 (-7.6 %) | 1863 (-0.3 %) |
| D [(0/90)5]s | 0 | 6950 | 6105 (-12.2 %) | 6101 (-12.2 %) |
| D [(0/90)5]s | 0.66 | 6581 | 3882 (-41.0 %) | 5491 (-16.6 %) |
| E [(+-30)6]s | 0 | 10105 | 8534 (-15.5 %) | 7488 (-25.9 %) |
| E [(+-30)6]s | 0.66 | 8745 | 5600 (-36.0 %) | 8503 (-2.8 %) |
| F [(+-45)6]s | 0 | 9651 | 9042 (-6.3 %) | 7850 (-18.7 %) |
| F [(+-45)6]s | 0.66 | 11020 | 8095 (-26.5 %) | 10851 (-1.5 %) |
| G [(+-60)6]s | 0 | 5790 | 5500 (-5.0 %) | 5338 (-7.8 %) |
| G [(+-60)6]s | 0.66 | 7107 | 5587 (-21.4 %) | 6339 (-10.8 %) |

Large holes (d/W >= 0.5): mean |error| 28.9 % -> 5.8 %. Plates without a hole: 7.7 % -> 11.8 %; the angle-ply plates E and F drop because the
platen also holds the lateral expansion (v = 0), which the test platens may let slide (not modelled: the GUI's rigid edge holds u and v;
a platen with v free, ROADMAP X100). Files with _rigid need the X96 code (on main since commit 8567c6f).

### All 14 measured plates with d/W >= 0.42

| Plate | d/W | Measured [lb] | Uniform edge load | Rigid platen |
|---|---|---|---|---|
| A aluminium | 0.50 | 2007 | 1523 (-24.1 %) | 1729 (-13.9 %) |
| A aluminium | 0.60 | 1995 | 1483 (-25.7 %) | 1853 (-7.1 %) |
| B [0_10]s | 0.42 | 7689 | 5416 (-29.6 %) | 7256 (-5.6 %) |
| B [0_10]s | 0.60 | 6464 | 3874 (-40.1 %) | 6432 (-0.5 %) |
| B [0_10]s | 0.66 | 6158 | 3437 (-44.2 %) | 6238 (+1.3 %) |
| C [90_10]s | 0.42 | 1607 | 1744 (+8.5 %) | 1772 (+10.3 %) |
| C [90_10]s | 0.66 | 1868 | 1726 (-7.6 %) | 1863 (-0.3 %) |
| D [(0/90)5]s | 0.42 | 6207 | 4784 (-22.9 %) | 5651 (-9.0 %) |
| D [(0/90)5]s | 0.60 | 6467 | 4182 (-35.3 %) | 5608 (-13.3 %) |
| D [(0/90)5]s | 0.66 | 6581 | 3882 (-41.0 %) | 5491 (-16.6 %) |
| E [(+-30)6]s | 0.61 | 8498 | 5961 (-29.8 %) | 8164 (-3.9 %) |
| E [(+-30)6]s | 0.66 | 8745 | 5600 (-36.0 %) | 8503 (-2.8 %) |
| F [(+-45)6]s | 0.66 | 11020 | 8095 (-26.5 %) | 10851 (-1.5 %) |
| G [(+-60)6]s | 0.66 | 7107 | 5587 (-21.4 %) | 6339 (-10.8 %) |

Mean |error| 28.1 % -> 6.9 %; within 10 %: 2 -> 9 of 14 plates.
