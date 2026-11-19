function [K,Kp,sec] = quadSecant(PQ,K,Kp,Fp,free,edof,T,useT)
% Module: plate (private)  |  used by: plateSolveQ
% nonlinear in-plane shear (E9) on a general mesh without large deflection (roadmap X44): the secant fixed point of secantPath with
% quadSecantPass; K, Kp become the stiffness of the converged ratios (quadStab and quadSolve then solve that state, as plateSolve
% keeps the state of plateSecant). Unchanged with sec = [] when PQ.sec is absent or large deflection is on (Newton path, quadSolve).
sec = []; if ~isfield(PQ,'sec') || isempty(PQ.sec) || nlinRequested(PQ), return; end
c = struct('PQ',PQ,'free',free,'edof',edof,'T',T,'useT',useT,'nn',PQ.mesh.nn,'nd',size(K,1));
[st,sec] = secantPath(PQ.sec,PQ.mesh.E,Fp,@(A,Fs) quadSecantPass(c,A,Fs)); K = st.K; Kp = st.Kp;
end
