function [st,sec] = plateSecant(P,g,md,F,fixed,free,map,mpc,amode)
% Module: plate (private)  |  used by: plateSolve
% nonlinear in-plane shear (roadmap E9): P.sec = struct R, L (cltAnalyze / makeLaminate), ro ([K n] per material row), steps
% (default 10). Load steps lambda = k/steps, each a secant fixed point started from the previous one (deformation theory: the
% result at a load does not depend on the path for proportional loading, as cltSecant). st: the state at the full load (secantStep);
% sec: ratio (E x n secant / initial ply shear modulus), e6 (E x 6 centroid strains), iter (passes per step), converged, warn,
% hist (lambda, e6hist, ratio per step, for the first-ply failure load)
c = struct('P',P,'g',g,'md',md,'fixed',fixed,'free',free,'map',map,'mpc',mpc,'amode',amode, ...
    'T',secantTerms(P.sec.R,P.sec.L),'rp',P.sec.ro(P.sec.L.mat(:),:));
ns = 10; if isfield(P.sec,'steps') && ~isempty(P.sec.steps), ns = P.sec.steps; end
lam = (1:ns)/ns; ratio = ones(g.E,numel(P.sec.L.t)); e6h = cell(1,ns); rh = e6h; it = zeros(1,ns); ok = true;
for s = 1:ns
    [st,ratio] = secantStep(c,F*lam(s),ratio);
    e6h{s} = st.e6; rh{s} = ratio; it(s) = st.iter; ok = ok && st.ok;
end
sec = struct('ratio',ratio,'e6',st.e6,'iter',it,'converged',ok,'warn',{{}},'hist',struct('lambda',lam,'e6hist',{e6h},'ratio',{rh}));
if ~ok, sec.warn = {'Nonlinear shear: the secant iteration did not settle in 200 passes at some load step (near the shear strength?): results are approximate.'}; end
end
