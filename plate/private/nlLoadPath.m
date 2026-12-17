function [Uf,info] = nlLoadPath(c,info)
% Module: plate (private)  |  used by: plateNLSolve
% load control of the large-deflection solve (as before X91): lambda_k = (k/steps)^power up to 1, Newton at each target; a step
% that does not converge is bisected (its midpoint is tried first), down to 1e-4 of the load. opt.branch = 'detect' (X102): critical
% points in info.crit and a warning when a bifurcation was passed
lamList = ((1:c.opt.steps)/c.opt.steps).^c.opt.power; k = 1; lam = 0; Uf = zeros(size(c.Ff)); [bs,info] = nlBranchInit(c.opt,false,info);
while lam < 1 - 1e-12
    lamN = lamList(k);
    [Ut,ok,it,U] = nlNewton(c,Uf,lamN);
    if ok
        info = nlRecord(info,c,U,lamN,it - 1);  % U holds the converged iterate (set at the start of the last iteration)
        [info,bs,Uf,lam] = nlBranch(c,info,bs,@(s) nlNewtonAt(c,Uf,lam + s*(lamN - lam)),Uf,lam,Ut,lamN); k = k + 1;   % bifurcations (X102, detect only)
    else
        if lamN - lam < 1e-4, nlStop(lam); end
        lamList = [lamList(1:k-1), (lam + lamN)/2, lamList(k:end)]; lastwarn('');   % bisect: try the midpoint first; a warning of the discarded trial must not reach the singular checks (X44)
    end
end
nlWarnPassed(info);
end
