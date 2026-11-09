function [sr,s,R] = pfSecant(sr,s,R,c)
% Module: failure (private)  |  used by: progressiveFailure
% nonlinear shear: event load by fixed point with the secant stiffness at the trial load (intact plies follow their law, a cracked or
% broken ply keeps its discounted linear shear); R per unit load at the secant state, for the mechanism test. c: Mi, Lp, loads, H, F,
% crit, roP, state, lam, nlS, big. Unchanged without a nonlinear law or a live loaded ply
if ~(c.nlS && isfinite(s) && s <= c.big/1e3), return; end
n = numel(c.state); rq = c.roP; rq(c.state > 0,:) = NaN; lt = max(c.lam,s);
for q = 1:50
    Rt = cltSecant(c.Mi,c.Lp,lt*c.loads,c.H,rq);
    [~,SRt] = failCalc(Rt.sigMm,Rt.sigMh,Rt.epsMm,Rt.epsMh,Rt.mrow,Rt.Me,c.F,c.crit);
    srt = min(reshape(SRt,2,n),[],1)'; srt(c.state == 2) = inf; ln = lt*min(srt);
    if abs(ln - lt) <= 1e-6*lt, break; end
    lt = ln;
end
sr = lt*srt; s = min(sr); R = Rt; R.sigMm = Rt.sigMm/lt;
end
