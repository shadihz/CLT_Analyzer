# Case studies (for a live demonstration)

Open a file with `CLT_Laminate_Analyzer`, then **File > Open model...**. The status line says whether the saved laminate results
reproduce. Press the button named in the file's note (Results > Plate shows the report, the mode table and the field maps).
All files were written by the program's own File > Save model. Figures and comparisons: docs/presentation/.

| File | Source | Press | Reference | This tool |
|---|---|---|---|---|
| crawley1979_76x76_*.mat, crawley1979_152x76_*.mat (6 plates) | Crawley 1979, J. Compos. Mater. 13, 195-205: AS/3501-6 cantilever plates, measured modes | Natural frequencies | 30 measured frequencies (Tables 3, 4) | mean error 7.3 % (Crawley's own FE 8.4 %); e.g. [+-45/-+45]s 152 x 76: 31.3 / 185.8 / 214 Hz measured, 31.9 / 191.1 / 226.9 Hz computed |
| nemeth1990_<laminate>_d<d/W>.mat (14 plates) | Nemeth 1990, NASA TP-3007: buckling of plates with a central hole, axial compression | Buckling load factor (P = factor x 10 N/mm x 241.3 mm) | 39 measured buckling loads | no / small holes within 5-20 %; large holes (d/W >= 0.5) up to 44 % low: the test squeezes the edge with a rigid platen, the tool applies a uniform edge load (ROADMAP X96) |
| adams2003_vrail_1/2/6.mat ([0]16, [0/90]4S, [+-45]4S) | Adams et al. 2003, FAA DOT/FAA/AR-03/63: V-notched rail shear, AS4/3501-6 | Solve | G 6.6 / 6.1 GPa, strengths 121 / 136 / 530 MPa | CLT Gxy equals the report's CLT (6.07, 21.35, 36.63 GPa); apparent gauge modulus 7.5 / 6.6 GPa (rigid rails idealised as a uniform edge load); first-ply failure at the notch root is a lower bound (38 / 75 / 244 MPa) |
| sixhole_shear_plain.mat, sixhole_shear_6holes.mat | capability demo, no published reference | Solve, Buckling load factor | (closed form for the plain panel without D16 / D26: 6.05 N/mm) | plain 5.01 N/mm (bend-twist coupling); six holes 3.67 N/mm (-27 %), peak shear flow 2.6 x, first-ply load factor 20.3 -> 6.3 |

Ply data come from each paper (Crawley App. B; Nemeth p. 2; Adams Table 2). Not given and assumed: G23 = E2 / 2.8 (Crawley, Nemeth);
Adams ply strengths from the library row AS4/3501-6 (WWFE-I, Soden et al. 1998). Adams test section modelled 28 mm wide instead of
25.4 mm (the solver needs room beside the 90 deg notch mouth).
