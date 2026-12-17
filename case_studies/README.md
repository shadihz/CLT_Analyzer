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
were estimated from displacements (Table 7, footnote b). The tool's loads are linear (eigenvalue) buckling loads of a perfectly flat plate, as in classical theory; the tests read their loads off the load-deflection curves of real, slightly curved plates, which accounts for much of the remaining spread (a large-deflection run with a measured imperfection would remove it; the paper gives no imperfection amplitudes). The table of 2026-12-10 had two wrong measured loads (B and D at d/W 0.42 are
B5 6842 and D5 6510 lb, not B4 / D4). Files with _rigid need the support type Rigid edge (normal only) (ROADMAP X100).

## Double-double laminates: Minak's checks of Tsai's claims (plan docs/plans/DD.md, validation group EG)

Source: G. Minak, "Double-Double (DD) study edition" (slides; no published paper found), and LamSearch DD v1.0 (browser tool and
user manual); every input and printed number with its slide: docs/presentation/cases/minak_dd.md. Material T300/5208 (library row =
slide 7), Tsai-Wu F12* = -0.5, ply 0.125 mm. DD strength on the homogenized laminate (ply strains = mid-plane strains), as Minak and
LamSearch do, unless "real stack" is said. Helpers: validation/private/ddEquiv, lamR, ddGrid, ddPlate.

| Claim (slide) | Minak's verdict | This tool | Row |
|---|---|---|---|
| Universal invariants, Trace 206.5 GPa (21) | confirmed | same to the printed digits | EG1 |
| Trace the same for every layup (22) | confirmed | 19 of 20 values to the digit; [+-0/+-60] 2A66* printed 44.0 is a slip (43.9 from his own row sum and slide 24); the hard quad is [0_5/+-45/90] | EG2 |
| One test gives all stiffnesses (24) | confirmed | same; Tsai's T700 percentages within 0.44 points | EG3 |
| A DD for any quad stiffness (12) | with conditions | same angles; no plain DD for 50/40/10 and [0_5/+-45/90]; zone 1 is 3/8/4 plies (printed 20/53/27 %) | EG4 |
| Tsai's fuselage zones, one DD per quad (42) | not checked by Minak | Tsai's printed DD has the quad's A* within 1 % of Trace in 3 of 10 zones; 2.8-6.0 % in the others (zone 2 = QI: exact [+-22.5/+-67.5], printed +-22/+-63) | EG5 |
| Stacking order irrelevant after repeats (16) | with conditions | same to the digit | EG6 |
| Homogenized without symmetry (35) | with conditions | same to the digit (metric max abs(D*-A*)/A11*, max abs(B*)/A11*, found by reproduction); the D* error is all D16*, D26*: D11* = A11* | EG7, EG8 |
| Thin DD warps after cure (35) | qualitative | cool-down 177 -> 22 C: abs(kappa) 8.7 / 1.27 / 0.31 / 0.076 / 0.019 1/m at 4-64 plies (mostly kappa_x, kappa_y from B11, B22), as 1/n^2; a 300 mm panel bows about 3.5 mm at 16 plies, 0.9 mm at 32 | EG9 |
| Negative CTE for shrink-fit (49) | not checked | hoop CTE [+-60] -2.6, [+-30] +12.3 1e-6/K | EG10 |
| Stronger than quad, seven loads (32) | with conditions, +1.6 % | [+-27.5/+-60] 2.074, quad 3/10/3 2.041, QI 1.798 (same) | EG11 |
| Where the advantage comes from (33) | DD wins on combined loads | 1.014 0.877 1.000 1.063 1.250 1.118 (same) | EG12 |
| The real DD stack is as strong (new) | - | no: the free 32-ply [+-27.5/+-60]8T stack reaches first-ply failure at 1.80, 13 % below the homogenized 2.074 and below the symmetric quad; the deficit falls only as 1/n (6.7 % at 64, 3.4 % at 128 plies) | EG16 |
| Lighter than quad (37) | 30-50 % lighter than QI | DD and QI thicknesses the same; our tailored quad (4-ply steps, all angles present) 1.50/1.50/2.00/4.00/8.00 mm against his 1.00/1.25/2.00/4.00/7.75 | EG14 |
| LamSearch worked example, strength | - | [+-0/+-51] 0.6238, field quad 50/40/10 0.6263 (LamSearch 0.624, 0.626) | EG13 |
| LamSearch with buckling | - | thinnest DD [+-40/+-65], 23.89 -> 24 plies (same); FE of the homogenized laminate = Galerkin within 0.4 %; the real 24-ply stack buckles 0.9 % lower | EG15 |

Hole (plate FE, LamSearch panel 500 x 150 mm, simply supported, Nx, central hole d = 50 mm, mapped mesh x4, converged to 0.4 %):
DD [+-40/+-65]6T 335.6 -> 327.8 N/mm (-2.3 %); quad [45/0/-45/0/90/0/-45/45]2s (32 plies) 694.5 -> 671.5 (-3.3 %). Per mass the
24-ply DD carries 3.0 mm, the quad 4.0 mm: scaled by h^3 the DD buckles 15 % higher than the quad.
Monte Carlo (study/monteCarlo, 2000 samples, seed 1; every ply angle sd 1 deg, ply thickness CoV 3 %), 32-ply real stacks under L5:
DD [+-27.5/+-60]8T mean 1.805, CoV 3.35 %, B-basis 1.722; quad [45/-45/0/90/45/-45/0/90/45/-45/0/90/45/-45/45/-45]s mean 2.141,
CoV 3.05 %, B 2.053 (the 0 deg plies of the quad cannot scatter: the tool takes angle scatter as a CoV of the angle, ROADMAP X104).
Not testable by calculation or not in the tool today: ply drops and tapering, continuous angles in the optimiser (ROADMAP X33),
unsymmetric stacks and moments in the optimiser (X34), optimisation on the FE plate (X32 open part), Tsai's omni envelopes and his
rating tables (inputs not given), fatigue, layup speed, test counts.

| File | Press | Shows |
|---|---|---|
| dd_minak_cooldown_n1/n4/n8.mat | (laminate results on open) | [+-20/+-66]nT at 22 C after a 177 C cure: curvatures in the laminate report |
| dd_minak_27p5_60_32ply_L5.mat | (laminate results on open) | the real 32-ply best DD under L5: Tsai-Wu ratio 1.80 (homogenized 2.07) |
| dd_lamsearch_24ply.mat, dd_lamsearch_24ply_hole.mat | Buckling load factor | 336.9 / 333.4 N/mm on the file's mesh |
| quad_lamsearch_32ply_hole.mat | Buckling load factor | 695.3 N/mm on the file's mesh |
