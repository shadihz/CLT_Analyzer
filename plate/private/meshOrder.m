function m = meshOrder(m,P)
% Module: plate (private)  |  used by: plateSolveHole, plateSolveSkew
% element order of a quadrilateral mesh: P.order = 9 gives the 9-node MITC9 mesh (plateQuad9, roadmap B5); 4 or absent keeps 4 nodes
if isfield(P,'order') && isequal(P.order,9), m = plateQuad9(m); end
end
