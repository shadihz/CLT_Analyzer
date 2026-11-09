function type = laminateType(C,D,tolD)
% Module: core (private)  |  used by: classifyLaminate
% name of the laminate type: the first entry of the ordered table whose condition holds (scalar flags, so & is the plain test)
fullIso = C.quasiIso & C.Bzero & C.D_orth & abs(D(1,1)-D(2,2)) < tolD & abs(D(3,3)-(D(1,1)-D(1,2))/2) < tolD;
tbl = {fullIso,                    'Fully isotropic laminate (in-plane and bending)'
       C.quasiIso & C.symGeom,     'Symmetric quasi-isotropic laminate (in-plane isotropic, bending anisotropic)'
       C.quasiIso,                 'Quasi-isotropic (in-plane isotropic) laminate'
       C.specialOrtho & C.symGeom, 'Symmetric, SPECIALLY ORTHOTROPIC laminate (no coupling at all)'
       C.orthotropic,              'ORTHOTROPIC laminate (all 16/26 terms vanish) with extension-bending coupling'
       C.symGeom & C.A_orth,       'Symmetric laminate, membrane-orthotropic (bending-twisting coupling present)'
       C.symGeom,                  'Symmetric laminate, anisotropic (extension-shear coupling present)'
       C.antisym,                  'Antisymmetric laminate (extension-bending / shear-twisting coupling)'
       C.Bzero,                    'Not geometrically symmetric, but B = 0 (uncoupled)'
       true,                       'Unsymmetric laminate (extension-bending coupling present)'};
type = tbl{find([tbl{:,1}],1),2};
end
