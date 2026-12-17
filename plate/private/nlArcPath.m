function [Uf,info] = nlArcPath(c,info)
% Module: plate (private)  |  used by: plateNLSolve
% arc-length path control of the large-deflection solve (roadmap X91; Crisfield 1981 cylindrical arc length, Riks 1979): each step
% moves the arc length dl along the equilibrium path (nlArcStep), so load maxima and the descending branch are passed. First dl =
% the displacement of today's first load step on the initial tangent; after a step dl * sqrt(6 / iterations), within 0.5 ... 2 dl;
% nlArcStep limits the predicted load increment to 1 / opt.steps (opt.steps sets the resolution, as in load control); a failed step halves dl (down to 1e-3 of the first, then the error of load control). The path ends at the full load (a step that
% crosses lambda = 1 is replaced by Newton at lambda = 1 from the interpolated state), at lambda <= 0, or after opt.maxSteps steps
% (default 10 x opt.steps): info.full false then, the solution is the last step. info.limit = [lambda step] of the first maximum.
% opt.branch (X102, nlBranch): critical points are detected and with 'switch' the path leaves at bifurcations; a switched path
% does not end at lambda <= 0 (an arch branch runs through negative loads and comes back).
o = c.opt; Uf = zeros(size(c.Ff)); lam = 0; prev = []; maxS = o.maxSteps;
[~,K] = c.res(Uf,0); dl = (1/o.steps)^o.power*norm(K\c.Ff); dmin = 1e-3*dl; [bs,info] = nlBranchInit(o,true,info);
while info.steps < maxS
    [Ut,lt,ok,it,U,dl] = nlArcStep(c,Uf,lam,dl,prev);
    if ok && lt >= 1, [Ut,ok,it,U] = nlNewton(c,Uf + (1 - lam)/(lt - lam)*(Ut - Uf),1); lt = 1; end
    if ~ok
        dl = dl/2; lastwarn('');                 % a warning of the discarded trial must not reach the singular checks (X44)
        if dl < dmin, nlStop(lam); end
        continue
    end
    info = nlRecord(info,c,U,lt,it - 1);
    [info,bs,Uf,lam,prev] = nlBranch(c,info,bs,@(s) nlArcStep(c,Uf,lam,s*dl,prev),Uf,lam,Ut,lt);   % bifurcations (X102)
    if lam == 1 || (lam <= 0 && ~bs.sw), break; end
    dl = dl*min(2,max(0.5,sqrt(6/max(it - 1,1))));
end
k = find(diff(info.lambda) < 0,1); info.limit = [info.lambda(k) k - 1];
info.path = 'arc'; info.full = lam == 1;
end
