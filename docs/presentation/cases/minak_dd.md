# Minak - double-double (DD) laminates, study edition: the claims and the checks
Source: G. Minak, "Double-Double (DD) study edition" (slide deck, 57 slides, "Based on the work of Stephen W. Tsai (Stanford) and
co-authors, ECCM22"; supplied by the user 2026-12-17, kept local, not in git). No journal or conference paper by Minak on DD found
(web search 2026-12-17, two queries); the deck is the primary source. Second reference: LamSearch DD (browser tool written for the
course, rewrite of B. Vermes' MATLAB LamSearch) and its user manual v1.0, November 2026 (15 pages; both local).
Slide numbers below are the deck's. "Check" slides are Minak's own recalculations for one material; Tsai's numbers are quoted on
the slides before them. The LamSearch page carries a self-check that reproduces slide 32 (R = 2.074): the two references are
probably not independent of each other.

## Material and method of the Check slides (slide 7)
- T300/5208 carbon/epoxy (Tsai and Hahn data): Ex 181 GPa, Ey 10.3 GPa, nu_x 0.28, Es 7.17 GPa; X = X' = 1500, Y 40, Y' 246,
  S 68 MPa. Ply thickness 0.125 mm (slide 36; LamSearch preset t = 0.125).
- CLT: A* = A/h, B* = 2B/h^2, D* = 12D/h^3 (slide 5). Strength: Tsai-Wu first-ply failure, F12* = -1/2.
- Strength ratio R; R4 = R at 4 plies; R(n plies) = R4 n/4; plies needed = 4 SF / R4 (slide 6; example R4 0.624, SF 1.5 -> 9.6 ->
  12 plies; check 0.624 x 12/4 = 1.87 >= 1.5).
- Slide 7 warns: the strength numbers use another criterion than Tsai's (omni envelopes), so sizes are not comparable, trends are.

## Claims with numbers (Check slides; verdict as printed)
1. Universal invariants (slides 20-21). Q11 181.81, Q22 10.35, Q66 7.17 GPa; Trace 206.5 GPa; U1* 0.370 (Tsai 0.371),
   U5* 0.130 (Tsai 0.129), Q11* = Q11/Tr 0.880 (Tsai 0.88-0.89). CONFIRMED.
2. Trace the same for every layup (slide 22), A11* / A22* / 2A66* / sum (GPa): UD 181.8 / 10.3 / 14.3 / 206.5; QI 76.4 / 76.4 /
   53.8 / 206.5; hard quad 129.1 / 43.4 / 34.0 / 206.5; DD [+-0/+-60] 102.7 / 59.9 / 44.0 / 206.5; DD [+-20/+-66] 81.2 / 72.9 / 52.4 /
   206.5. CONFIRMED. (Hard quad layup not named on slide 22; 129.1 fits 50/40/10 - to confirm in the build.)
3. One measurement gives all stiffnesses (slides 23-24). Tsai's example [0/-60/60/0] T700/2510: E1 = 0.88 Tr -> Tr 144 GPa,
   A11 72, A22 42, A66 15, A12 13 GPa; Ex 68, Ey 40 GPa, nu 0.31. Check, DD [+-0/+-60] T300/5208 (Tsai T700 in brackets):
   A11*/Tr 49.7 % (50), A22*/Tr 29.0 % (29), A66*/Tr 10.6 % (10.4), A12*/Tr 8.6 % (9.0), E1/Tr 47.2 % (47); E1 = 97.5 GPa ->
   Tr 206.6 -> A22* 59.9 GPa. CONFIRMED.
4. A DD for (almost) any quad stiffness (slides 11-12). V1 = mean cos 2theta, V2 = mean cos 4theta; quad V1 = f0 - f90,
   V2 = f0 + f90 - f45; DD cos 2Phi, cos 2Psi = V1 +- sqrt((1 + V2)/2 - V1^2), exists iff 2V1^2 - 1 <= V2 <= (1 - 2|V1|)^2.
   Table (quad % 0/45/90; V1; V2; limit; equivalent DD): QI 25/50/25; 0.00; 0.00; 1.00; [+-22.5/+-67.5] | soft 10/80/10; 0.00;
   -0.60; 1.00; [+-31.7/+-58.3] | zone 1 20/53/27; -0.07; -0.07; 0.75; [+-26.1/+-69.1] | hard 50/40/10; 0.40; 0.20; 0.04; none |
   hard [0_5/+-45/90]; 0.50; 0.50; 0.00; none. Text: closest plain DD misses the hard quad by 7.6 %; "[0_2/+-0/+-60]" matches
   exactly (printed so; meaning to settle in the build). CONFIRMED WITH CONDITIONS.
   Tsai's fuselage panel, T800/3900 (slide 42; zone; quad plies 0/+-45/90; total; equivalent DD; DD plies): 1 3/8/4 15 +-26/+-69 16 |
   2 4/8/4 16 +-22/+-63 16 | 3 4/10/3 17 +-22/+-62 18 | 4 5/8/4 17 +-19/+-66 18 | 5 9/12/6 27 +-20/+-71 28 | 6 8/16/8 32 +-22/+-63 32 |
   7 13/16/10 39 +-19/+-70 40 | 8 8/10/8 26 +-18/+-66 26 | 9 9/12/7 28 +-19.5/+-69.5 28 | 10 24/24/25 73 +-16/+-67 72.
   Slide 43: one DD [+-20/+-66] for all zones (16 to 72 plies); one quad everywhere would be +20 % weight (no inputs given).
5. Stacking order inside the block hardly matters (slides 14-16). DD [+-20/+-66], A11* 81.2 GPa; D11* range over the 24 orders and
   largest |B*| (GPa): n = 1: 33.0-129.4, 32.1; n = 4: 78.2-84.2, 8.0; n = 8: 80.5-82.0, 4.0. "True from about 4 repeats (+-4 %)".
   CONFIRMED WITH CONDITIONS. Slide 15 counts: 24 (4-ply quad), > 1 000 (6-ply), > 25 000 (8-ply), 1 (DD).
   Reproduced to the printed digits in a scratch prototype (2026-12-17).
6. Homogenized without mid-plane symmetry (slides 34-35). DD plies; D* error; B* coupling | QI sym plies; D* error:
   4; 20.0 %; 39.6 % | 8; 68.0 % || 8; 5.0; 19.8 | 16; 32.8 || 16; 1.3; 9.9 | 32; 16.1 || 32; 0.3; 4.9 | 64; 8.0 || 64; 0.1; 2.5 |
   128; 4.0. Text: "a thin DD ... can warp after cure until about 32 plies, 4 mm". CONFIRMED WITH CONDITIONS.
   Laminate and metric are not printed on slide 35. Reproduced exactly in a scratch prototype (2026-12-17) with DD [+-20/+-66]_n,
   QI [0/45/-45/90]_ns, D* error = max|D* - A*| / A11*, B* coupling = max|B*| / A11*. Finding: D11* = A11* exactly for every n; the
   DD "D* error" is all in D16*, D26* (bending-twisting).
7. Thinner minimum gauge (slide 36; ply; min block; min laminate, mm): QI [0/+-45/90]ns 0.125, 1.00, 2.00 | hard [0_5/+-45/90]ns 0.125,
   2.00, 4.00 | DD 8 repeats 0.125, 0.50, 4.00 | DD thin ply 8 repeats 0.062, 0.25, 2.00 (arithmetic).
8. Stronger than quad (slides 30-33). Seven normalised load cases (sigma1, sigma2, sigma6): L1 (1,0,0), L2 (-1,0,0), L3 (0,0,1),
   L4 (1,0.5,0), L5 (1,0,0.5), L6 (0,0.5,1), L7 (0,1,0); LamSearch result (Tsai) [+-22.5/+-60]. Check at 100 MPa average stress,
   DD on a 2.5 deg grid, every 16-ply quad; worst case over the 7 loads, R: best DD [+-27.5/+-60] 2.07; best 16-ply quad (19/63/19 %)
   2.04; QI 1.80. "+1.6 % over the best quad, +15 % over QI; the source quotes +7 %". CONFIRMED WITH CONDITIONS.
   Single loads (best DD; DD / quad): tension sigma1 [+-5/+-5] 1.01; compression sigma1 [+-0/+-0] 0.88; shear sigma6 [+-45/+-45] 1.00;
   biaxial (1, 0.5, 0) [+-35/+-37.5] 1.06; tension + shear [+-22.5/+-22.5] 1.25; biaxial + shear [+-60/+-60] 1.12 (the last two
   loads not given numerically; read as L5 and L6 - to confirm). Compression: a quad with one 90 ply rates 12 % higher (Tsai-Wu
   interaction term).
   Tsai's tables, not checkable here (inputs missing): slide 27 strength ratings R (MPa) of DD for T4708/MR (omni envelopes, QI
   811 MPa, [+-0/+-90] 1131 MPa = 1.39 QI); slide 31 best DD per application (fuselage +-30/+-88 1.45 QI; upper wing +-0/+-68 1.49;
   lower wing +-11/+-66 1.17; submarine hull +-29/+-75 1.06; +7 % over the best quad), loads not given.
9. Lighter than quad (slide 37). Ny = Nx/2, SF 1.5; DD in 4-ply steps, best symmetric balanced quad with the 10 % rule, QI
   (Nx N/mm; DD; quad; QI mm; saving vs quad; vs QI): 100; 0.50; 1.00; 1.00; 50 %; 50 % | 250; 1.00; 1.25; 2.00; 20 %; 50 % |
   500; 2.00; 2.00; 3.00; 0 %; 33 % | 1000; 3.50; 4.00; 5.00; 12 %; 30 % | 2000; 7.00; 7.75; 10.00; 10 %; 30 %.
   "30-50 % lighter than QI; 0-20 % lighter than a tailored quad"; the 100 N/mm DD is one block, "which would warp".
   CONFIRMED WITH CONDITIONS. Quad thicknesses imply 2-ply steps (8, 10, 16, 32, 62 plies); QI 8-ply steps.
10. Negative CTE for shrink-fit (slide 49): inner skin [+-60] shrinks when heated (one direction), outer skin [+-30] expands. No
    numbers.
11. Scorecard (slide 52): confirmed - universal invariants, Trace fixed, one test gives all stiffnesses, always orthotropic in-plane;
    with conditions - homogenized without symmetry, stacking order irrelevant, a DD for any stiffness, stronger than quad, lighter
    than quad; not checkable by calculation - fatigue, layup speed, test counts.

## Claims without numbers to check (experimental or manufacturing)
Tapered DD beams in fatigue, 500 000 cycles at 60 % (slide 39, NIAR); hat stiffener -41.5 % (slide 40, Kappel, AS4/8552,
[+-19.7/+-67]); weight savings of four structures (slide 41, inputs not given); single ply drops and card sliding (slide 38);
test pyramid and qualification (slides 44-45); NCF layup 4-8x faster (slide 46); double skins and grids (slides 48, 50).

## LamSearch DD (manual section 8, worked example; page defaults read from the HTML)
- T300/5208 as above, Tsai-Wu F12* -0.5, SF 1.5, panel 500 x 150 mm simply supported, 6 x 6 Ritz terms, DD step 1 deg, buckling
  grid 5 deg, field-quad minimum share 10 %.
- Main load cases (N/mm; Nx, Ny, Nxy), from the page source (the PDF table is garbled): L1 250, 50, 25 | L2 -200, -25, 40 |
  L3 75, 75, 100 | L4 125, -75, 0 | L5 -50, 100, -60; plus 44 random cases, seed 1, uniform between the min and max of each
  component (JavaScript generator: the 44 cases are read from the page's Load cases panel in the build, not regenerated).
- Results: strength only, strongest DD [+-0/+-51] R4 0.624 (control: random case R25); best field quad 50/40/10 R4 0.626 (-0.4 %).
  With buckling: thinnest DD [+-40/+-65], 24 plies (3.0 mm); thinnest buildable quad sublaminate 32 plies (8-ply 3/4/1, 4.0 mm):
  DD 25 % lighter; field quad 10/70/20 needs 24.3 plies. 50/40/10 has no plain DD (V2 0.20 > (1 - 0.8)^2 = 0.04).
- LamSearch assumptions: homogenized A* for strength (ply strains = mid-plane strains), homogenized D = A* h^3/12 for buckling,
  Rayleigh-Ritz with D16, D26 and Nxy; coupling labels B*/A11* < 5 % homogenized, 5-10 % some, > 10 % strong ("above about 5 %,
  expect warping after cure"). Validated by its author against closed forms and a Python script, not against the MATLAB LamSearch.

## Gaps and ambiguities
- Slide 22 hard quad and slide 32 quad search (ply shares of 16 plies, balanced, symmetric?) not fully defined.
- Slide 12 "[0_2/+-0/+-60]" and "misses by 7.6 %" (which stiffness norm?).
- Slide 33 combined loads not given numerically; slide 37 quad rules (2-ply steps, 10 % rule) inferred from the thicknesses.
- Slide 31 averages over seven materials; slide 27 material T4708/MR not in our library and its omni envelopes are not ours.
- LamSearch random cases come from a JavaScript generator.
