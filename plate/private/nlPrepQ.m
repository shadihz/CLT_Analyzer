function m = nlPrepQ(PQ,m)
% Module: plate (private)  |  used by: quadSolve
% large deflection on a general mesh (static and transient): refusals (hygrothermal loads, nonlinear in-plane shear on MITC3+ triangles;
% inclined constraints work since X80, quadSolve refuses them with the transient) and the precomputed element geometry m.pre
if isfield(PQ,'NM') && any(PQ.NM(:) ~= 0), error('plateSolveQ:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
secOn = isfield(PQ,'sec') && ~isempty(PQ.sec);
if secOn && isfield(m,'plus') && m.plus, error('plateSolveQ:secantPlus','Large deflection with nonlinear in-plane shear (option 7) is not available on MITC3+ triangles (the condensed bubble keeps the initial stiffness): choose MITC3, or switch large deflection or option 7 off.'); end   % X44
m.pre = plateQuadPre(m,PQ);
end
