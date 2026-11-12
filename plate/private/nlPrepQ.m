function m = nlPrepQ(PQ,m,useT)
% Module: plate (private)  |  used by: quadSolve
% large deflection on a general mesh (static and transient): refusals (triangles, inclined constraints, hygrothermal loads) and the
% precomputed element geometry m.pre (plateQuadPre)
if size(quadElementType(m),2) == 3, error('plateSolveQ:order','Large deflection is available with the 4-node and 9-node quadrilateral elements only: choose a quadrilateral mesh.'); end   % triangles (X63)
if useT, error('plateSolveQ:nlInclined','Large deflection is not available with constraints on inclined edges yet.'); end
if isfield(PQ,'NM') && any(PQ.NM(:) ~= 0), error('plateSolveQ:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
m.pre = plateQuadPre(m);
end
