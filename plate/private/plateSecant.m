function [st,sec] = plateSecant(P,g,md,F,fixed,free,map,mpc,amode,U0)
% Module: plate (private)  |  used by: plateSolve
% nonlinear in-plane shear (roadmap E9) on the rectangular grid: P.sec = struct R, L (cltAnalyze / makeLaminate), ro ([K n] per
% material row), steps (default 10); U0 prescribed displacement (X99); the load steps of secantPath with the grid pass gridSecantPass. st: K, uv, ks, Kf, mpc, Uf, e6 of
% the full load; sec: ratio, e6, iter, converged, warn, hist (secantPath)
c = struct('P',P,'g',g,'md',md,'F',F,'U0',U0,'fixed',fixed,'free',free,'map',map,'mpc',mpc,'amode',amode);
[st,sec] = secantPath(P.sec,g.E,@(A,lam) gridSecantPass(c,A,lam));
end
