function [owner,fixed,st,warnC] = quadConstraints(PQ,m,nd,tol)
% Module: plate (private)  |  used by: plateSolveQ
% constraints on a quadrilateral mesh: w fixed directly, the pairs (u,v) and (bx,by) in the frame of their edge (st.frame angle per
% node and pair, st.has); conflicting frames lock both global components. owner = constraint index per fixed DOF
quadRailRefuse(PQ.cons); nn = m.nn; owner = zeros(nd,1); fixed = false(nd,1); warnC = {};
edgesM = sort([m.quads(:,[1 2]); m.quads(:,[2 3]); m.quads(:,[3 4]); m.quads(:,[4 1])],2); if isfield(m,'edges'), edgesM = m.edges; end   % 9-node: sub-edges through the mid-side nodes
st = struct('frame',zeros(nn,2),'has',false(nn,2),'req',false(nn,2,2),'conf',false(nn,2),'ownP',zeros(nn,2,2),'cConf',zeros(nn,2),'lfC',false(nn,2,2),'phiC',zeros(nn,2));   % pair 1 = u,v ; pair 2 = bx,by
for c = 1:numel(PQ.cons)
    s = PQ.cons(c);
    [idx,w_] = quadConsNodes(s,m,tol,edgesM); if ~isempty(w_), warnC{end+1} = w_; end %#ok<AGROW>
    phi = 0; if isfield(s,'tang') && ~isempty(s.tang), phi = mod(atan2(s.tang(2),s.tang(1)),pi); if phi > pi - 1e-12, phi = 0; end, end
    if s.dof(3), dd = 5*(idx - 1) + 3; fresh = owner(dd) == 0; owner(dd(fresh)) = c; fixed(dd) = true; end
    st = quadConsPairs(st,s,idx,phi,c);
end
st = quadConflicts(st);
[owner,fixed] = quadLock(st,owner,fixed);
end
