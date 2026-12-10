# Crawley 1979 - flat graphite/epoxy cantilever plates (spec for FE reproduction)

Source: E. F. Crawley, "The Natural Modes of Graphite/Epoxy Cantilever Plates and Shells", J. Compos. Mater. 13 (July 1979) 195-205. PDF: validation/benchmarks/sources/crawley-1979-...pdf (scanned, read from page images).

## Specimens (flat G/E plates only; shells and G/E-Al sandwich omitted except note below)
- Material Hercules AS/3501-6 graphite/epoxy, 8 plies, symmetric laminates (p.196).
- Sizes: 76 mm x 76 mm (3" x 3", AR 1, Table 3) and 152 mm x 76 mm (6" x 3", AR 2, Table 4). Table 2 header "(LENGTH X WIDTH)".
- Thickness: NOT stated. Nominal ply thickness 0.13 mm (0.0052 in) -> 8 plies = 1.04 mm (my product, not quoted). Plates were "linearly corrected to a reference thickness" (value not given).
- Layups (Table 1, each tested at AR 1 and 2): [0_2/±30]_s, [0/±45/90]_s, [±45/∓45]_s.
  Expanded: [0,0,+30,-30]_s ; [0,+45,-45,90]_s ; [+45,-45,-45,+45]_s (my expansion of the notation).
- Aluminum calibration plates (Table 2, 0.0416 in thick; observed AR1 1B 153.0, 1T 367.1, 2B 922.5, 1C 1213, 2T 1336 Hz; calc 151.9/369.7/937.7/1193/1356) are an isotropic check; handbook Al properties not listed.

## Boundary conditions
- Cantilever: one 76 mm edge clamped in an aluminum block 25 x 152 x 152 mm with 3 bolts; a 76 x 25 mm Al loading tab bonded to the base (p.196-197). Other three edges free.
- Clamped depth / free length not stated; whether the tab shortens the free length is unclear (assume free length = 76 or 152 mm as tabulated).

## Ply properties (Appendix B, p.205: "static measurements ... M.I.T. and Grumman", used in the paper's FE)
| E_L 128 GPa (18.5e6 psi) | E_T 11 GPa (1.6e6 psi) | nu_LT 0.25 | G_LT 4.48 GPa (0.650e6 psi) |
| G_13 1.53 GPa (0.222e6 psi) | density 1.5e3 kg/m3 (0.055 lb/in3) | ply 0.13 mm | G_23: not given (G_TT'?) |
- Paper notes in-plane moduli too high vs dynamic values (cause of 5-17% over-prediction). Transverse shear cut 20% changed f by <1%.

## Measured (observed) and paper-calculated frequencies, Hz. B bending, T torsion, C chordwise. Modes listed in observed order. Mean of nominally identical samples.
Table 3, 76 x 76 mm (AR 1), obs / calc / %diff:
| [0_2/±30]_s | 1B 234.2/261.9/11.8 | 1T 362./363.5/0.4 | 1C 728.3/761.8/4.6 | 2B 1449./1662./14.7 | 2C 1503./1709./13.7 |
| [0/±45/90]_s | 1B 196.4/224.3/14.2 | 1T 418./421.8/0.9 | 1C 960./1012./5.4 | 2B 1215./1426./17.4 | 2T 1550./1722./11.1 |
| [±45/∓45]_s | 1B 131.2/138.9/5.9 | 1T 472./499.5/5.8 | 2B 790.5/805.0/1.8 | 1C 1168./1326./13.5 | 2T 1486./1648./10.9 |
Table 4, 152 x 76 mm (AR 2), obs / calc / %diff:
| [0_2/±30]_s | 1B 58.3/65.37/12.1 | 1T 148./137.5/-7.1 | 2B 362.7/408.3/12.6 | 2T 508./525.6/3.5 | 1C 546./588.3/7.7 |
| [0/±45/90]_s | 1B 48.6/55.58/14.4 | 1T 169./175.4/3.8 | 2B 303.0/345.3/14.0 | 2T 554./591.8/6.8 | 1C 739./820.1/11.0 |
| [±45/∓45]_s | 1B 31.3/31.90/1.9 | 2B 185.8/191.3/3.0 | 1T 214./228.2/6.6 | 3B 533./565.3/6.1 | 2T 653./708.3/8.5 |
Paper's calc: RS40 8-node shear-deformable shell element, 3x3 grid (AR1), 6x3 (AR2), subspace iteration.
Nodal-pattern figures: Fig 2 (labelled AR 1, printed beside Table 4 data) and Fig 3 (AR 2).

## Gaps / ambiguities
- Plate thickness, clamp depth, G_23, fibre volume fraction not given.
- Table 3/4 captions are inconsistent with Fig 2 caption ("aspect ratio = 1" under the 6x3 table); size taken from the table titles and Table 1.
- Ply sign notation ± / ∓ is typeset ambiguously in the scan; expansion above is inferred.
- Sandwich plates [0_4/Al]_s etc. (Table 5, 6x3, Al core 1.8 mm / 0.040 in, 2024-T3) exist but Al properties and ply count are not fully given; not extracted.
