function m = nlPrepQ(PQ,m,useT)
% Module: plate (private)  |  used by: quadSolve
% large deflection on a general mesh (static and transient): refusals (inclined constraints, hygrothermal loads, nonlinear in-plane shear
% on MITC3+ triangles; triangles accepted since X63) and the precomputed element geometry m.pre (plateQuadPre)
if useT, error('plateSolveQ:nlInclined','Large deflection is not available with constraints on inclined edges yet.'); end
if isfield(PQ,'NM') && any(PQ.NM(:) ~= 0), error('plateSolveQ:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
secOn = isfield(PQ,'sec') && ~isempty(PQ.sec);
if secOn && isfield(m,'plus') && m.plus, error('plateSolveQ:secantPlus','Large deflection with nonlinear in-plane shear (option 7) is not available on MITC3+ triangles (the condensed bubble keeps the initial stiffness): choose MITC3, or switch large deflection or option 7 off.'); end   % X44
m.pre = plateQuadPre(m,PQ);
end
