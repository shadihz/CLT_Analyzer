# Case studies (for a live demonstration)

Open a file with `CLT_Laminate_Analyzer`, then **File > Open model...**. The status line says whether the saved laminate results
reproduce. Press the button named in the file's note (Results > Plate shows the report, the mode table and the field maps).
All files were written by the program's own File > Save model and hold a solved plate. The .mat files stay local (.gitignore, user decision 2026-12-10): a fresh clone has only this README. Figures: docs/presentation/ (local too).

| File | Source | Press | Reference | This tool |
|---|---|---|---|---|
| crawley1979_76x76_*.mat, crawley1979_152x76_*.mat (6 plates) | Crawley 1979, J. Compos. Mater. 13, 195-205: AS/3501-6 cantilever plates, measured modes | Natural frequencies | 30 measured frequencies (Tables 3, 4) | mean error 7.3 % (Crawley's own FE 8.4 %); e.g. [+-45/-+45]s 152 x 76: 31.3 / 185.8 / 214 Hz measured, 31.9 / 191.1 / 226.9 Hz computed |
| nemeth1990_<laminate>_d<d/W>.mat (14 plates) | Nemeth 1990, NASA TP-3007: buckling of plates with a central hole, axial compression | Buckling load factor (P = factor x 10 N/mm x 241.3 mm) | 39 measured buckling loads; Table 8 analysis (no hole) | no hole: Table 8 within 0.6 % (validation EB1, EB2), tests 4.9 % mean; large holes (d/W >= 0.5) up to 44 % low with the uniform edge load |
| nemeth1990_<laminate>_d<d/W>_rigid.mat (7 plates, d/W >= 0.5) | as above, loaded by a rigid platen (support row Rigid edge (normal only), u0 = -1 mm, the edge free to slide; ROADMAP X96, X100) | Buckling load factor (P = factor x platen force, Results > Plate reactions, row 7) | measured buckling loads | d/W >= 0.42: mean error 27.6 % (uniform load) -> 6.7 % (rigid platen); see the table below |
| adams2003_vrail_1/2/6.mat ([0]16, [0/90]4S, [+-45]4S) | Adams et al. 2003, FAA DOT/FAA/AR-03/63: V-notched rail shear, AS4/3501-6 | Solve | G 6.6 / 6.1 GPa, strengths 121 / 136 / 530 MPa | CLT Gxy equals the report's CLT (6.07, 21.35, 36.63 GPa); apparent gauge modulus 7.5 / 6.6 GPa (rigid rails idealised as a uniform edge load); first-ply failure at the notch root is a lower bound (38 / 75 / 244 MPa) |
| adams2003_vrail_1/2/6_rigid.mat | as above, the moving rail rigid (v0 = 0.05 mm, u held; ROADMAP X96) | Solve | G 6.6 / 6.1 GPa | apparent gauge modulus 7.28 / 6.62 / 38.03 GPa: rigid rails change it by -2.5 / 0 / +2.5 %; rails that rotate about their load pins (support type Rigid rail, X98) give the same values. Independent CalculiX models (same section; real 25.4 mm section; full specimen bonded to steel rails, 2-D and 3-D) agree with the tool within 0.6 %, so the gap to the paper's FE (1.07-1.11, 1.007) comes from that FE, not from this model (ROADMAP X98 done, rows EF1, EF2, EF5) |
| sixhole_shear_plain.mat, sixhole_shear_6holes.mat | capability demo, no published reference | Solve, Buckling load factor | (closed form for the plain panel without D16 / D26: 6.05 N/mm) | plain 5.01 N/mm (bend-twist coupling); six holes 3.67 N/mm (-27 %), peak shear flow 2.6 x, first-ply load factor 20.3 -> 6.3 |

Ply data come from each paper (Crawley App. B; Nemeth p. 2; Adams Table 2). Not given and assumed: G23 = E2 / 2.8 (Crawley, Nemeth);
Nemeth aluminium E = 11.0e6 psi as in the paper's text, kept by user decision on 2026-12-16 because it fits the tests with holes better (its Table 8 analysis used 10.0e6: the tool's no-hole aluminium load is then 1782 lb, Table 8 1773);
Adams ply strengths from the library row AS4/3501-6 (WWFE-I, Soden et al. 1998). Adams test section modelled 28 mm wide instead of
25.4 mm (the solver needs room beside the 90 deg notch mouth).

## Nemeth 1990 with a rigid platen (ROADMAP X96, X100)

Model (rebuilt 2026-12-11): the 9.5 in square between the fixtures (a = b = 241.3 mm; the 10 in plate has 0.25 in of each end inside the
fixture), loaded ends clamped with the Poisson expansion free (Clamped + Roller u, v held at one point), unloaded edges w only. This is
the paper's own analysis: Table 8 P / end shortening / t equals E1 for [0_10]s, and the tool reproduces Table 8 within 0.6 % (validation
EB1; the first model, 10 in long with one end fixed in u and v, was up to 17 % low). Rigid platen: support row Rigid edge (normal only),
u0 = -1 mm, the edge free to slide; P [lb] = buckling factor x platen force.

### All 21 measured plates without a hole or with d/W >= 0.42

| Plate | d/W | Measured [lb] | Uniform edge load | Rigid platen |
|---|---|---|---|---|
| A aluminium | 0 | 1872 | 1960 (+4.7 %) | 1960 (+4.7 %) |
| A aluminium | 0.50 | 2007 | 1553 (-22.6 %) | 1812 (-9.7 %) |
| A aluminium | 0.60 | 1995 | 1472 (-26.2 %) | 1909 (-4.3 %) |
| B [0_10]s | 0 | 9256 | 9225 (-0.3 %) | 9225 (-0.3 %) |
| B [0_10]s | 0.42 | 6842 | 5703 (-16.7 %) | 7806 (+14.1 %) |
| B [0_10]s | 0.60 | 6464 | 3942 (-39.0 %) | 6775 (+4.8 %) |
| B [0_10]s | 0.66 | 6158 | 3466 (-43.7 %) | 6527 (+6.0 %) |
| C [90_10]s | 0 | 2292 | 2485 (+8.4 %) | 2485 (+8.4 %) |
| C [90_10]s | 0.42 | 1607 | 1740 (+8.2 %) | 1778 (+10.7 %) |
| C [90_10]s | 0.66 | 1868 | 1686 (-9.8 %) | 1877 (+0.5 %) |
| D [(0/90)5]s | 0 | 6950 | 6535 (-6.0 %) | 6535 (-6.0 %) |
| D [(0/90)5]s | 0.42 | 6510 | 5016 (-23.0 %) | 6049 (-7.1 %) |
| D [(0/90)5]s | 0.60 | 6467 | 4185 (-35.3 %) | 5835 (-9.8 %) |
| D [(0/90)5]s | 0.66 | 6581 | 3811 (-42.1 %) | 5659 (-14.0 %) |
| E [(+-30)6]s | 0 | 10105 | 9760 (-3.4 %) | 9760 (-3.4 %) |
| E [(+-30)6]s | 0.61 | 8498 | 6014 (-29.2 %) | 8601 (+1.2 %) |
| E [(+-30)6]s | 0.66 | 8745 | 5580 (-36.2 %) | 8826 (+0.9 %) |
| F [(+-45)6]s | 0 | 9651 | 10706 (+10.9 %) | 10706 (+10.9 %) |
| F [(+-45)6]s | 0.66 | 11020 | 7807 (-29.2 %) | 10978 (-0.4 %) |
| G [(+-60)6]s | 0 | 5790 | 5837 (+0.8 %) | 5837 (+0.8 %) |
| G [(+-60)6]s | 0.66 | 7107 | 5295 (-25.5 %) | 6357 (-10.5 %) |

No hole: mean |error| 4.9 % (was 7.7 % with the uniform load, 11.8 % with the rigid platen holding v). d/W >= 0.42 (14 plates):
uniform 27.6 %, rigid platen 6.7 %; within 10 %: 2 / 10 of 14. Not matched by the model: C1 buckled in two axial half-waves; the F loads
were estimated from displacements (Table 7, footnote b). The table of 2026-12-10 had two wrong measured loads (B and D at d/W 0.42 are
B5 6842 and D5 6510 lb, not B4 / D4). Files with _rigid need the support type Rigid edge (normal only) (ROADMAP X100).
