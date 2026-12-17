# Adams, Moriarty, Gallegos, Adams 2003 - V-notched rail shear, AS4/3501-6 carbon/epoxy
Citation: Adams D.O., Moriarty J.M., Gallegos A.M., Adams D.F., "Development and Evaluation of the V-Notched Rail Shear Test for Composite Laminates", DOT/FAA/AR-03/63, Sept 2003. Source PDF: dot_94486_DS1.pdf. Numbers below are as printed (sections 3, 5, 6; Tables 2, 10, 11, 12).

## Specimen (the "modified V-notched", Fig 76; sec 3.3.4, 6.3.2.5)
- Overall 76.2 mm (3.00 in) wide x 56.4 mm (2.22 in) tall; three 25.4 mm (1.00 in) zones across the width: grip | test section | grip. Thickness about 2.0 mm (16 plies x about 0.13 mm cured, sec 5.2; FE used 2.0 mm, sec 3.3.1).
- Two opposed 90 deg V-notches in the test section, top and bottom edges, depth 12.7 mm (0.50 in), NDR (depth / height) = 0.225 (Table 3). Gage height between notch tips = 56.4 - 2 x 12.7 = 30.99 mm (derived by me, not printed). Notch tips sharp in the baseline; variants with tip radius 1.3 mm and 0.64 mm (Fig 19, total height then 54.1 mm), notch angles 70/110 deg (Figs 17, 18), NDR 0.150-0.300 with h = 84.6 ... 42.4 mm (Table 3): FE only, not tested.
- Compact version (Fig 77): 66.8 mm x 35.1 mm, grips 25.4 mm, test section 16.0 mm, notch depth 7.87 mm; used only for modulus (Table 12).
- No holes/cutouts. Load direction y (along 56.4 mm); fibres 0 deg lie along x (across the width, sec 5.6).

## Layups / material
- 16-ply AS4/3501-6: [0]16, [0/90]4S, [(0/90)2/+-45/0/90]S (25% +-45), [0/+-45/90]2S (50%), [+-45/90/+-45/0/+-45]S (75%), [+-45]4S (100%) (Table 5).
- Lamina (Table 2, [0]16 row, FE input; units GPa, Ex-fibre dir.): E1 141.34 (20.50 Msi), E2 9.17, E3 9.17, G12 6.07 (0.88 Msi), G23 3.59, G13 6.07; v12 0.25, v23 0.29, v13 0.25. Homogenized [0/90]4S row: Ex=Ey 75.50, Gxy 6.07, vxy 0.03. Ply thickness 0.13 mm (about 0.005 in), sec 5.2.
- Same GPa values appear for [0/+-45/90]2S (55.16, G 21.37) and [+-45]4S (21.03, G 36.61) rows of Table 2 (CLT cross-check values).
- Lamina strengths (Xt, Xc, Yt, Yc, S) are NOT given in the report.

## Loading / support (sec 3.2, 3.4, 5.5, 5.6)
- Two steel side rails clamp the left and right 25.4 mm grip zones (bolt torque 41 N-m); test section between is free. Rails are pulled in opposite y directions (axial load), crosshead 1.27 mm/min. FE: half-model by symmetry, bolts omitted, specimen perfectly bonded to the rails (Fig 23 rail 152 mm tall x 31.5 / 25.4 / 44.5 mm).
- Reduction for the tool: grip zones = edge segments with u_y = +/- d, u_x = 0 (or u_x free); notch faces free; shear stress tau = F / (gage height x t) (sec 5.6).

## Reference results
- Shear strength, modified V-notched, 3 specimens each (Table 10, MPa mean/SD): [0]16 121/7.8; [0/90]4S 136/0.7; 25% 313/15.7; 50% 418/32.8; 75% 439/1.4; [+-45]4S 530/26.2. Table 11: [0/90]4S 136 (V-rail) vs 148 (Iosipescu).
- Shear modulus (Table 12, GPa, mean/SD): [0]16 V-notched rail 6.6/0.1, Iosipescu 5.9/0.1, compact 5.9/0.2; [0/90]4S V-notched rail 6.1/0.2, Iosipescu 5.9/0.2, compact 5.8/0.2. Fit between 0.2% and 0.6% shear strain; centre strain gage on the rail-shear specimen.
- FE (sec 4.8, Fig 73 graph only): G_calc/G_actual for the 6.4 / 11.4 / 19.1 mm gages is 1.07-1.11 for [0]16, about 1.007 ([0/90]4S, text "0.7 percent" sec 6.4.2); full notch-to-notch gage is accurate. Shear stress contour maps Figs 49-51 (normalized, graphs only).

## Gaps
- Lamina strengths absent; failure-criterion checks need Table 5/other AS4/3501-6 data from outside this report. Exact Fig 76 notch-tip radius/sharpness is not stated in text (sharp baseline implied).
- Rail steel modulus not printed in this report (Hussain & Adams 2004 Table 2 uses 208 GPa). Strain-gage position for 0.2-0.6% fit not tabulated.
- Stress/strain fields exist only as normalized contour figures (Figs 49-72), no numeric table.

## Tool against independent models (ROADMAP X98, 2026-12-16)
- Gauge ratio G_app / G12, 6.4 mm gauge: tool 1.184 ([0]16) and 1.062 ([0/90]4S); CalculiX plane stress 1.189 / 1.068 (same section),
  1.183 / 1.071 (real 25.4 mm section), 1.185 / 1.070 (full specimen bonded to steel rails); CalculiX 3-D with rails 1.181 / 1.065.
- The paper's FE (1.07-1.11, about 1.007) is not reproduced by any of these; its coarse SOLID45 mesh and nodal-strain averaging are the
  remaining difference. Numbers: validation/benchmarks/adams2003_x98.source.txt, rows EL1, EL2, EL5.
