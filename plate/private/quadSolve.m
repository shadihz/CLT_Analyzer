function [Up,m,nlOn,nlinfo,fintNL] = quadSolve(PQ,m,Kf,Kp,Fp,free,edof,useT,nd)
% Module: plate (private)  |  used by: plateSolveQ
% solution in the edge frames Up: linear, or large deflection (von Karman; not with inclined constraints or hygrothermal loads).
% m gains the precomputed geometry m.pre on the large-deflection path
lastwarn(''); Up = zeros(nd,1); nlOn = nlinRequested(PQ); nlinfo = []; fintNL = [];
if nlOn && isfield(m,'type'), error('plateSolveQ:order','Large deflection is available with the 4-node quadrilateral elements only: choose 4-node elements.'); end   % 9-node and triangle meshes
if nlOn
    if useT, error('plateSolveQ:nlInclined','Large deflection is not available with constraints on inclined edges yet.'); end
    if isfield(PQ,'NM') && any(PQ.NM(:) ~= 0), error('plateSolveQ:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
    m.pre = plateQuadPre(m);
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - Kp(free,free),Fp(free),free,nd,m,PQ.ABD,PQ.As,true(m.E,1),edof,PQ.nlin); Up(free) = Uf;
else
    Up(free) = Kf\Fp(free);
end
end
