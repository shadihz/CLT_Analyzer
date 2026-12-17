function [Ut,lt,ok,it,U,dl] = nlArcStep(c,Uf,lam,dl,prev)
% Module: plate (private)  |  used by: nlArcPath
% one arc-length step from the converged state (Uf, lam) (Crisfield 1981, cylindrical: |DU| = dl, no load term). Predictor along the
% tangent solution q = K \ Ff, its direction by the sign of prev' q (prev = previous step increment; forward on the first step);
% corrector nlArcCorrect. ok false without convergence or with complex roots. Ut, lt = state at the end; it = iterations + 1; U = full
% vector of the last evaluated iterate. dl is cut so that the predicted load increment is at most 1 / opt.steps (the stiff parts keep
% the resolution of load control)
[~,K] = c.res(Uf,lam); q = K\c.Ff; dl = min(dl,norm(q)/c.opt.steps);
s = 1; if ~isempty(prev) && prev'*q < 0, s = -1; end
Dl = s*dl/norm(q);
[Ut,lt,ok,it,U] = nlArcCorrect(c,Uf,lam,Dl*q,Dl,dl);
end
