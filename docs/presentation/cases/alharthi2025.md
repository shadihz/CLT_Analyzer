# Alharthi & Abdellah 2025 - T800/924C compression, one and two holes
Citation: Alharthi H., Abdellah M.Y., Polymers 17, 124 (2025), doi:10.3390/polym17010124. Source PDF: polymers-17-00124-v2.pdf.
The numbers below are the FE (Abaqus, Hashin progressive damage) and experiment values of Soutis et al. [6] quoted in the paper.

## Specimen
- Plate: width 50 mm, total length 245 mm, gauge length 145 mm, thickness 3.1 mm (Sec. 3, citing [6]).
- Plies: 24, stacking [(+-45/0_2)_3]_s. Ply thickness NOT stated (3.1/24 = 0.129 mm is derived, not quoted).
- Hole d = 5 mm (two-hole study, Sec. 3). Spacing a between holes: a/d = 1.5 ... 3.5 in Tables 3-4 (text also says 3.5d to 7.5d: inconsistent).
- Holes on the plate axis of symmetry: Fig. 3b two TRANSVERSE holes (side by side across the width), Fig. 3c two LONGITUDINAL holes (one behind the other along the load). Centre of the hole pair is not given numerically.
- Size-effect series (single central hole): d = 5, 7, 10, 15 mm (Fig. 6, compared with Soutis & Fleck [31]; values only in the figure).

## Ply properties (Table 1, T800/924C, ref [25])
- E1 161 GPa; E2 = E3 9.25 GPa; nu12 = nu13 = nu23 = 0.34 (column header order "mu13, mu12, mu23" as printed); G12 = G13 = 6 GPa; G23 printed "56" (probably 5.6 or a typo; not usable as is).
- Table 2 (printed for the laminate [(+-45/0_2)_3]_s, ref [6]): XT 1615, XC 63, Yc 225, SL 109 [26], ST 109 MPa; (GIC)t 31, (GIC)c 31, (GIC)tM 0.575, (GIC)cM 50.575 kJ/m2 (column labels as printed).
- Table 2 labels look wrong: XC 63 MPa and Yc 225 MPa cannot be fibre/matrix compression of a carbon ply (the headings seem shifted). Not safe as Xc/Yt/Yc/S inputs.
- Hashin forms in Eqs. (1)-(4); no ply-level Tsai-Wu or max-stress data.

## Boundary conditions and loading
- 3D continuum-shell model (SC8R), dynamic explicit, tabulated amplitude. Load on one end, opposite end fixed (Fig. 4d). Said to be compression ("compression load", Sec. 4.2) but the loading direction/sign is not stated explicitly in Sec. 3. Side edges free (not stated).

## Reference results (nominal stress, MPa; Soutis et al. [6] experiment vs paper HDFEM)
Table 3, two transverse holes (a/d: exp / HDFEM / %err): 1.5: 358/375/4.72; 2: 413/400/-3.23; 2.5: 427/423/-0.88; 3: 465/450/-3.12; 3.5: 470/463/-1.54.
Table 4, two longitudinal holes: 1.5: 516/495/-4.07; 2: 494.5/480/-2.93; 2.5: 473/475/0.42; 3: 451.5/477/5.65; 3.5: 438.6/451/2.83.
Fitted correction (CCL, Eq. 12 and 14): transverse f = 0.47 + 0.64 a/d; longitudinal f = -0.21 + 1.21 a/d (as printed; the longitudinal trend decreases with a/d in Table 4, so the sign/form looks inconsistent).
Fig. 6 (d = 5..15 mm single hole vs Soutis & Fleck): figure only, no numbers. Single-hole strength for d = 5 mm and the unnotched strength sigma_u are NOT tabulated.

## Gaps and ambiguities
- No single-hole reference value, no unnotched strength, no ply thickness, no plate-edge boundary detail.
- Table 1/2 headers are garbled (see above); G23 and Xc/Yc unreliable.
- Strength here is a nominal stress (load/(W t), probably gross) from a progressive-damage FE, not a buckling or first-ply result; a first-ply tool will under-predict the ultimate values.
- Failure of the compressive specimens includes delamination/matrix cracking, outside a plate-FE tool.
