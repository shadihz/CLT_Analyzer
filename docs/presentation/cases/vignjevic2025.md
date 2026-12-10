# Vignjevic et al. 2025 - 24-ply CFRP cantilever plate (spec for FE reproduction)

Source: R. Vignjevic, N. Djordjevic, J. de Caceres Prieto, N. Filipovic, M. Jovicic, G. Jovicic, "Natural Frequency and Damping Characterisation of Aerospace Grade Composite Plates", Vibration 2025, 8, 72. PDF: validation/benchmarks/sources/vibration-08-00072.pdf.

## Specimen (Sec 2.1, Fig 3)
- Three identical "square" plates, 24 plies, thickness 4.6 mm (-> ply 0.1917 mm, my division, not quoted). UD carbon fibre/epoxy ("new aerospace grade"; system not named).
- Fig 3 dimensions: 20 mm clamped strip + 80 mm free length (x); measurement points at 70 mm from the clamp edge, 35 mm either side of the symmetry line (Points 1, 3; Point 2 on the line). Plate width (y) NOT dimensioned; "square" implies 100 mm x 100 mm overall (inferred).
- Stacking, as printed (Sec 2.1 p.6): [±45/(0/-45/90/45)_2/0/-45/0_2/45/[(0/-45/90/45)_2/0/±45]]. Balanced, not symmetric. Counting gives 26 plies, not 24 (text and sequence conflict).
- Orientation 1 = layup as above, x along plate length from the clamp; Orientation 2 = plate rotated 90 deg.

## Boundary conditions
- One edge clamped in shaker clamp, clamping depth 20 mm, screw torque 40 N/m; other three edges free. Excitation by base shake (2 g, sweep 300-2000 Hz, 5 Hz/s; check at 1 Hz/s).
- FE: LS-DYNA, plate+clamp solid model (8-node solids, 4 or 8 through thickness) and shell/solid plate with fixed end.

## Ply properties (Table 2 "UD lamina elastic properties", used in the paper's FE; clamp: Table 1 Al 75 GPa, rho 2.8e3, nu 0.3; steel 210 GPa, rho 7.85e3, nu 0.3)
| rho 1.65e3 kg/m3 | E11 tension 139 GPa, compression 117 GPa | E22 tension 8.72 GPa, compression 9.66 GPa | E33 10.4 GPa (t), 10.7 GPa (c) |
| G12 = G13 = G23 = 5.4 GPa | nu12 0.3, nu13 0.11, nu23 0.17 |
- Table 2 gives separate tension/compression moduli; no single E1/E2 stated (choose and record). G23 = 5.4 GPa is as printed (equals G12).

## Measured frequencies, Hz (Tables 4 Orientation 1, 5 Orientation 2; mean over panels 1-3 and 3 laser points, subtraction of clamp motion)
| Orientation | f1 | f2 | f3 | f4 |
| 1 (Table 4 average) | 397.4 (sd 13.06) | 1056.5 (sd 22.25) | 1249.14 (sd 13.27) | 1316 (sd 8.77) |
| 2 (Table 5 average) | 453.7 (sd 8.42) | 1094.2 (sd 20.59) | 1250.9 (sd 17.92) | 1318.1 (sd 20.23) |
- Per-test f1 Orient. 1: 400.6, 401.6, 408.2, 374, 401.6, 408.3, 373.2, 401.5, 407.6; Orient. 2: 451.2, 457.8, 459.4, 451.5, 455, 459.5, 431.6, 457.4, 460.
- Table 3 (sweep-rate check, Orient. 2): 1 Hz/s 453.7, 1094.2, 1250.9, 1318.1; 5 Hz/s 451.2, 1100.0, 1247.0, 1317.0.
- Text: modes 3-4 probably coupled with the shaker (unreliable); mode 1 pure bending, mode 2 symmetric bending about the longitudinal axis (text) though a torsion-like mode is hinted in Fig 5 discussion.

## Paper's FE frequencies (Appendix A Table A1, Hz; text extraction garbled, values as read: 10 modes)
| Mode | Orient 1 | Orient 2 |
| 1 | 518 | 473 | 2 | 1020 | 989 | 3 | 2770 | 2830 | 4 | 3160 | 2970 | 5 | 3910 | 3710 |
| 6 | 3960 | 3960 | 7 | 5240 | 5210 | 8 | 5910 | 5730 | 9 | 5940 | 5880 | 10 | 6100 | 6100 |
(The PDF text shows "5.18 x 10^2, 4.73 x 10^2, 1.02 x 10^3, 9.89 x 10^2, 2.77 x 10^3 ..."; I converted them. Text says discrepancy of the FE vs test is within 15% (mode 1) and 9% (mode 2); mode 6 near 4000 Hz is a clamp-coupled mode.)

## Gaps / ambiguities
- Plate width and exact free length (80 mm drawn; 70 mm to the measuring points); "square" only in abstract.
- Ply count (24 vs 26 in the printed sequence), ply thickness, fibre system not stated.
- Table 2 has only tension/compression E11, E22; poor match between measured Orient. 1 and 2 (f1 differs 14%) points to the stacking/orientation convention (which axis is x) being important.
- Paper FE includes the clamp; a pure clamped-edge plate model will differ.
