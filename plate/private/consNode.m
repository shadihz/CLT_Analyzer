function [fixed,owner] = consNode(n,c,cs,pt,L,g,fixed,owner)
% Module: plate (private)  |  used by: consPoint
% fix the flagged DOF of mesh node n for constraint c (the first constraint to fix a DOF owns its reaction)
if L < g.tol && ~any(any(g.nodes(g.active,:) == n,2)), error('plateSolve:pointSupport','Point support C%d at (%g, %g) is in a cutout: there is no material there. Move it.',cs.row,pt(1),pt(2)); end
for d = find(cs.dof)
    k = 5*(n-1)+d;
    if ~fixed(k), owner(k) = c; end
    fixed(k) = true;
end
end
