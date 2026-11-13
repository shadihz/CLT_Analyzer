function m = nlPrepQ(PQ,m,useT)
% Module: plate (private)  |  used by: quadSolve
% large deflection on a general mesh (static and transient): refusals (inclined constraints, hygrothermal loads; triangles accepted since X63) and the
% precomputed element geometry m.pre (plateQuadPre)
if useT, error('plateSolveQ:nlInclined','Large deflection is not available with constraints on inclined edges yet.'); end
if isfield(PQ,'NM') && any(PQ.NM(:) ~= 0), error('plateSolveQ:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
m.pre = plateQuadPre(m,PQ);
end
