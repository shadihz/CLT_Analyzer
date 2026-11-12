function Xi = triGraded(loops,P,hfun,hmin,hmx)
% Module: plate (private)  |  used by: plateTriMesh
% interior nodes for a size function hfun (roadmap X53): one equilateral lattice per size level hmin*sqrt(2)^l, each kept where the
% asked size falls in its level; from the coarsest level down, a finer point closer than 0.8 of its spacing to a kept point is dropped
q = sqrt(2); nL = floor(log(hmx/hmin)/log(q) + 1e-9); Xi = zeros(0,2);
lev = @(X) min(nL,floor(log(hfun(X)/hmin)/log(q) + 1e-9));
for l = nL:-1:0
    s = hmin*q^l; C = triLattice(loops,P,s,@(X) lev(X) == l);
    if ~isempty(Xi) && ~isempty(C), C = C(nearDist(C,Xi) > 0.8*s,:); end
    Xi = [Xi; C]; %#ok<AGROW>
end
end
