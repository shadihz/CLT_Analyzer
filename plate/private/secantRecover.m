function sx = secantRecover(Res,R,L)
% Module: plate (private)  |  used by: plateRecover
% secant state of a nonlinear-shear result for the recovery: ratio (E x n), Dq (3 x 3 x n, Qbar part per unit (ratio - 1)) and the
% element ABD (E x 36); [] for a linear result
sx = []; if ~isfield(Res,'secant'), return; end
T = secantTerms(R,L); sx = struct('ratio',Res.secant.ratio,'Dq',T.Dq,'ABDe',secantABD(T,Res.secant.ratio));
end
