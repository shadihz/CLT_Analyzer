function [Ut,lt,ok,it,U,dl] = nlArcStep(c,Uf,lam,dl,prev)
% Module: plate (private)  |  used by: nlArcPath
% one arc-length step from the converged state (Uf, lam) (Crisfield 1981, cylindrical: |DU| = dl, no load term). Predictor along the
% tangent solution q = K \ Ff, its direction by the sign of prev' q (prev = previous step increment; forward on the first step);
% corrector: Newton correction dr = K \ R plus d q, with d from the arc-length condition (nlArcRoot). ok false without convergence
% or with complex roots. Ut, lt = state at the end; it = iterations + 1; U = full vector of the last evaluated iterate. dl is cut
% so that the predicted load increment is at most 1 / opt.steps (the stiff parts keep the resolution of load control)
[~,K] = c.res(Uf,lam); q = K\c.Ff; dl = min(dl,norm(q)/c.opt.steps);
s = 1; if ~isempty(prev) && prev'*q < 0, s = -1; end
Dl = s*dl/norm(q); DU = Dl*q; ok = false;
for it = 1:c.opt.maxit
    [R,K,U] = c.res(Uf + DU,lam + Dl);
    if c.conv(R,lam + Dl), ok = true; break; end
    dr = K\R; q = K\c.Ff; [d,good] = nlArcRoot(DU,dr,q,dl);
    if ~good, break; end
    DU = DU + dr + d*q; Dl = Dl + d;
end
Ut = Uf + DU; lt = lam + Dl;
end
