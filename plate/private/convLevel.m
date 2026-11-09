function cv = convLevel(cv,k,Pk,P,fi)
% Module: plate (private)  |  used by: plateConvergence
% solve level k (input Pk) and record mesh size, DOF, max |w|, strain energy and (fi = {R,L,Fs}, non-empty) max failure index
t0 = tic; Res = plateSolve(Pk);
cv.nx(k) = Pk.nx; cv.ny(k) = Pk.ny; cv.nel(k) = Pk.nx*Pk.ny; cv.dof(k) = Res.nd; cv.h(k) = sqrt(P.a*P.b/cv.nel(k));
cv.val(1,k) = max(abs(Res.w(:)));
cv.val(2,k) = 0.5*(Res.F(:)'*Res.U(:));
if ~isempty(fi)
    NM = zeros(6,1); if isfield(Pk,'NM'), NM = Pk.NM; end
    Rec = plateRecover(Res,fi{1},fi{2},fi{3},NM); cv.val(3,k) = max(Rec.FImax);
end
cv.time(k) = toc(t0);
end
