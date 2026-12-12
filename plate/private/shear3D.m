function K = shear3D(R,L,ab)
% Module: plate (private)  |  used by: namedShear
% transverse shear stiffness matched to 3-D cylindrical bending (roadmap X92): K = K0 .* [f1 sqrt(f1 f2); sqrt(f1 f2) f2], K0 = ABAQUS
% rule (abqShear); f1 makes the FSDT strip in x (cylBendFSDT, side a / h) give the 3-D strip deflection (cylBend3D), f2 the same in y
% (side b / h, laminate mirrored x <-> y); alternated scalar solves until f settles. Units scaled to h = 1 (A / h, B / h^2, D / h^3).
h = R.h; s = [1 1 1 h h h]; N = R.ABD./(h*(s'*s)); K0 = abqShear(R,L)/h; t = diff(R.z(:)')/h;
C6 = arrayfun(@(k) layerC6(R,L,k),1:numel(L.t),'UniformOutput',false); P = [2 1 3 5 4 6];
wx = cylBend3D(C6,t,ab(1)/h); wy = cylBend3D(cellfun(@(C) C(P,P),C6,'UniformOutput',false),t,ab(2)/h); f = [1 1];
for it = 1:50
    fo = f;
    f(1) = exp(fzero(@(e) log(cylBendFSDT(N,scaledK(K0,[exp(e) f(2)]),ab(1)/h)/wx),log(f(1))));
    f(2) = exp(fzero(@(e) log(cylBendFSDT(N(P,P),scaledK(K0([2 1],[2 1]),[exp(e) f(1)]),ab(2)/h)/wy),log(f(2))));
    if max(abs(f./fo - 1)) < 1e-12, break; end
end
K = h*scaledK(K0,f);
end
