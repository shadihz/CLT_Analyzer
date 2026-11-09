function C = classifyLaminate(R,L)
% Module: core (public)  |  used by: <GUI>
% Recognise laminate type from layup and from the ABD matrices
% Steps (core/private): layupSymmetry, abdFlags, laminateType.
A = R.A; B = R.B; D = R.D; h = R.h;
tolA = 1e-6*max(abs(A(:))); tolB = 1e-6*h*max(abs(A(:))); tolD = 1e-6*max(abs(D(:)));
wrap = @(x) abs(mod(x+90,180)-90);            % distance to nearest multiple of 180 deg
[C.symGeom,C.antisym] = layupSymmetry(L,h);
C.antisym   = C.antisym && ~C.symGeom;
C = abdFlags(C,A,B,D,tolA,tolB,tolD);
C.orthotropic = C.A_orth && C.B_orth && C.D_orth;
C.specialOrtho = C.Bzero && C.A_orth && C.D_orth;
C.crossply  = all(wrap(L.th(:)) < 1e-6 | wrap(L.th(:)-90) < 1e-6);
C.quasiIso  = C.A_orth && abs(A(1,1)-A(2,2)) < tolA && abs(A(3,3)-(A(1,1)-A(1,2))/2) < tolA;
C.type = laminateType(C,D,tolD);
end
