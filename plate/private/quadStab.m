function [Kf,ks,inpl] = quadStab(PQ,K,Kf,free,nn)
% Module: plate (private)  |  used by: plateSolveQ
% weak in-plane springs (PQ.stab, default on) on the free u, v DOF inpl (positions in free), stiffness ks = 1e-9 x mean u diagonal
ks = 0; inpl = [];
if isfield(PQ,'stab') && ~PQ.stab, return; end
inpl = find(ismember(free,[5*(0:nn-1)' + 1; 5*(0:nn-1)' + 2])); dK = full(diag(K)); ks = 1e-9*mean(dK(1:5:end));   % as plateSolve; the maximum would follow the tiniest element of a graded mesh
Kf = Kf + sparse(inpl,inpl,ks*ones(numel(inpl),1),numel(free),numel(free));
end
