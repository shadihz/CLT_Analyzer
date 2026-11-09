function ff = plateFailureLoad(Res,Rec,R,L,Fs,NM)
% PLATEFAILURELOAD  first-ply failure load of a plate result: the fraction of the applied load at which the failure index reaches 1.
%   ff = plateFailureLoad(Res,Rec,R,L,Fs,NM)
%   Linear result: the response is proportional to the load, so the failure load factor is the minimum strength ratio of Rec.
%   Large-deflection or nonlinear-shear result (Res.nl, Res.secant): the response is NOT proportional to the load (a scaled strength ratio would be wrong), so the maximum
%   failure index is evaluated for every stored load step (Res.nl.e6hist) and the crossing FI = 1 is interpolated with a power law
%   FI ~ lambda^p between neighbouring steps (extrapolated below the first step when it has failed already).
%   ff.lambda   failure load factor (NaN: not reached at the full load; a value above 1 is a safety margin for linear results)
%   ff.method   'strength ratio' | 'load history';   ff.FIfull  maximum failure index at the full load
%   ff.lamHist, ff.FIhist  load factors and maximum failure indices of the stored steps (empty for linear results)
%   ff.exact    true when the crossing lies between two stored steps (interpolation), false when extrapolated below the first one
% Module: plate (public)  |  used by: <GUI>
ff = struct('lambda',NaN,'method','','FIfull',max(Rec.FImax),'lamHist',[],'FIhist',[],'exact',true);
if ~isfield(Res,'nl') && ~isfield(Res,'secant')
    ff.method = 'strength ratio'; sm = min(Rec.SRmin(isfinite(Rec.SRmin))); if ~isempty(sm), ff.lambda = sm; end
    return
end
[lam,e6h,rh] = resultHistory(Res);                % large deflection or nonlinear in-plane shear (roadmap E9): stored load steps
ff.method = 'load history'; K = numel(e6h); FI = zeros(1,K);
for k = 1:K
    Rk = Res; Rk.e6c = e6h{k}; if ~isempty(rh), Rk.secant.ratio = rh{k}; end
    Rc = plateRecover(Rk,R,L,Fs,NM); FI(k) = max(Rc.FImax);
end
ff.lamHist = lam; ff.FIhist = FI; ff.FIfull = FI(end);
[ff.lambda,ff.exact] = historyCrossing(lam,FI);
end
