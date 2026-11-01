function ff = plateFailureLoad(Res,Rec,R,L,Fs,NM)
% PLATEFAILURELOAD  first-ply failure load of a plate result: the fraction of the applied load at which the failure index reaches 1.
%   ff = plateFailureLoad(Res,Rec,R,L,Fs,NM)
%   Linear result: the response is proportional to the load, so the failure load factor is the minimum strength ratio of Rec.
%   Large-deflection result: the response is NOT proportional to the load (a scaled strength ratio would be wrong), so the maximum
%   failure index is evaluated for every stored load step (Res.nl.e6hist) and the crossing FI = 1 is interpolated with a power law
%   FI ~ lambda^p between neighbouring steps (extrapolated below the first step when it has failed already).
%   ff.lambda   failure load factor (NaN: not reached at the full load; a value above 1 is a safety margin for linear results)
%   ff.method   'strength ratio' | 'load history';   ff.FIfull  maximum failure index at the full load
%   ff.lamHist, ff.FIhist  load factors and maximum failure indices of the stored steps (empty for linear results)
%   ff.exact    true when the crossing lies between two stored steps (interpolation), false when extrapolated below the first one
% Module: plate (public)  |  used by: <GUI>
ff = struct('lambda',NaN,'method','','FIfull',max(Rec.FImax),'lamHist',[],'FIhist',[],'exact',true);
if ~isfield(Res,'nl')
    ff.method = 'strength ratio'; sm = min(Rec.SRmin(isfinite(Rec.SRmin))); if ~isempty(sm), ff.lambda = sm; end
    return
end
ff.method = 'load history'; K = numel(Res.nl.e6hist); lam = Res.nl.lambda(2:end); FI = zeros(1,K);
for k = 1:K
    Rk = Res; Rk.e6c = Res.nl.e6hist{k}; Rc = plateRecover(Rk,R,L,Fs,NM); FI(k) = max(Rc.FImax);
end
ff.lamHist = lam; ff.FIhist = FI; ff.FIfull = FI(end);
i = find(FI >= 1,1);
if isempty(i), return; end
if i == 1
    ff.exact = false;
    if K >= 2 && FI(2) > FI(1) && FI(1) > 0 && lam(2) > lam(1)
        p = max(log(FI(2)/FI(1))/log(lam(2)/lam(1)),0.1); ff.lambda = lam(1)*(1/FI(1))^(1/p);
    else
        ff.lambda = lam(1)/FI(1);
    end
else
    a = FI(i-1); b = FI(i);
    if a > 0, p = max(log(b/a)/log(lam(i)/lam(i-1)),0.1); ff.lambda = lam(i-1)*(1/a)^(1/p);
    else, ff.lambda = lam(i-1) + (lam(i) - lam(i-1))*(1 - a)/(b - a); end
end
end
