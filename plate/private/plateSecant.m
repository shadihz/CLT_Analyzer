function [st,sec] = plateSecant(P,g,md,F,fixed,free,map,mpc,amode)
% Module: plate (private)  |  used by: plateSolve
% nonlinear in-plane shear (roadmap E9) on the rectangular grid: P.sec = struct R, L (cltAnalyze / makeLaminate), ro ([K n] per
% material row), steps (default 10); the load steps of secantPath with the grid pass gridSecantPass. st: K, uv, ks, Kf, mpc, Uf, e6 of
% the full load; sec: ratio, e6, iter, converged, warn, hist (secantPath)
c = struct('P',P,'g',g,'md',md,'fixed',fixed,'free',free,'map',map,'mpc',mpc,'amode',amode);
[st,sec] = secantPath(P.sec,g.E,F,@(A,Fs) gridSecantPass(c,A,Fs));
end
