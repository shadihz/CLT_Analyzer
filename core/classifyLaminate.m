function C = classifyLaminate(R,L)
% Module: core (public)  |  used by: <GUI>
% Recognise laminate type from layup and from the ABD matrices
n = numel(L.t); th = L.th(:); t = L.t(:); m = L.mat(:);
A = R.A; B = R.B; D = R.D; h = R.h;
tolA = 1e-6*max(abs(A(:))); tolB = 1e-6*h*max(abs(A(:))); tolD = 1e-6*max(abs(D(:)));
wrap = @(x) abs(mod(x+90,180)-90);            % distance to nearest multiple of 180 deg
C.symGeom = true; C.antisym = true;
for k = 1:n
    j = n+1-k;
    same = (m(k) == m(j)) && abs(t(k)-t(j)) < 1e-9*h;
    C.symGeom = C.symGeom && same && wrap(th(k)-th(j)) < 1e-6;
    C.antisym = C.antisym && same && wrap(th(k)+th(j)) < 1e-6;
end
C.antisym   = C.antisym && ~C.symGeom;
C.Bzero     = all(abs(B(:)) < tolB);
C.A_orth    = abs(A(1,3)) < tolA && abs(A(2,3)) < tolA;
C.B_orth    = abs(B(1,3)) < tolB && abs(B(2,3)) < tolB;
C.D_orth    = abs(D(1,3)) < tolD && abs(D(2,3)) < tolD;
C.balanced  = C.A_orth;
C.orthotropic = C.A_orth && C.B_orth && C.D_orth;
C.specialOrtho = C.Bzero && C.A_orth && C.D_orth;
C.crossply  = all(wrap(th) < 1e-6 | wrap(th-90) < 1e-6);
C.quasiIso  = C.A_orth && abs(A(1,1)-A(2,2)) < tolA && abs(A(3,3)-(A(1,1)-A(1,2))/2) < tolA;
if C.quasiIso && C.Bzero && C.D_orth && abs(D(1,1)-D(2,2)) < tolD && abs(D(3,3)-(D(1,1)-D(1,2))/2) < tolD
    C.type = 'Fully isotropic laminate (in-plane and bending)';
elseif C.quasiIso && C.symGeom
    C.type = 'Symmetric quasi-isotropic laminate (in-plane isotropic, bending anisotropic)';
elseif C.quasiIso
    C.type = 'Quasi-isotropic (in-plane isotropic) laminate';
elseif C.specialOrtho && C.symGeom
    C.type = 'Symmetric, SPECIALLY ORTHOTROPIC laminate (no coupling at all)';
elseif C.orthotropic
    C.type = 'ORTHOTROPIC laminate (all 16/26 terms vanish) with extension-bending coupling';
elseif C.symGeom && C.A_orth
    C.type = 'Symmetric laminate, membrane-orthotropic (bending-twisting coupling present)';
elseif C.symGeom
    C.type = 'Symmetric laminate, anisotropic (extension-shear coupling present)';
elseif C.antisym
    C.type = 'Antisymmetric laminate (extension-bending / shear-twisting coupling)';
elseif C.Bzero
    C.type = 'Not geometrically symmetric, but B = 0 (uncoupled)';
else
    C.type = 'Unsymmetric laminate (extension-bending coupling present)';
end
end
