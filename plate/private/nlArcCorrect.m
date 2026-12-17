function [Ut,lt,ok,it,U] = nlArcCorrect(c,Uf,lam,DU,Dl,dl)
% Module: plate (private)  |  used by: nlArcStep, nlSwitch
% corrector of an arc-length step (Crisfield 1981, cylindrical: |DU| = dl, no load term) from the converged state (Uf, lam) and the
% predictor (DU, Dl): Newton correction dr = K \ R plus d q (q = K \ Ff), d from the arc-length condition (nlArcRoot). ok false
% without convergence or with complex roots. Ut, lt = state at the end; it = iterations + 1; U = full vector of the last evaluated iterate
ok = false;
for it = 1:c.opt.maxit
    [R,K,U] = c.res(Uf + DU,lam + Dl);
    if c.conv(R,lam + Dl), ok = true; break; end
    dr = K\R; q = K\c.Ff; [d,good] = nlArcRoot(DU,dr,q,dl);
    if ~good, break; end
    DU = DU + dr + d*q; Dl = Dl + d;
end
Ut = Uf + DU; lt = lam + Dl;
end
