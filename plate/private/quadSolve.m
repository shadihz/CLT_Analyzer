function [Up,m,nlOn,nlinfo,fintNL,tr] = quadSolve(PQ,m,Kf,Kp,Fp,free,edof,useT,nd,T,U0)
% Module: plate (private)  |  used by: plateSolveQ
% solution in the edge frames Up: linear, transient (PQ.analysis = 'transient', PQ.trans as plateSolve; tr = plateNewmark history, Up at
% the peak), or large deflection (von Karman; in the edge frames since X80; not with hygrothermal loads; also transient, roadmap X60,
% but not with inclined constraints).
% m gains the precomputed geometry m.pre on the large-deflection path. U0 prescribed displacement (X96, edge frames): linear, the load
% -Kp U0; large deflection, in the internal force; scaled with the load factor (Up holds it at the reported state)
lastwarn(''); Up = zeros(nd,1); nlOn = nlinRequested(PQ); nlinfo = []; fintNL = []; tr = [];
trOn = isfield(PQ,'analysis') && strcmp(PQ.analysis,'transient');
nl = {}; Fl = Fp - ~nlOn*(Kp*U0);
if nlOn, m = nlPrepQ(PQ,m); nl = {nlTransient(PQ.nlin,@(u,ft) nlFree(u,free,nd,m,PQ.ABD,PQ.As,true(m.E,1),edof,Kf - Kp(free,free),ft*U0))}; end
if trOn
    if nlOn && useT, error('plateSolveQ:nlInclined','The large-deflection transient analysis is not available with constraints on inclined edges yet (the static one is).'); end   % X80
    [Up(free),tr] = quadTransient(PQ,m,Kf,Fl,free,T,U0,nl{:}); Up = Up + U0*tr.ftp;
    if nlOn, fintNL = plateNLAssembleQ(Up,m,PQ.ABD,PQ.As,true(m.E,1),edof); end   % X64: reactions with the membrane force
elseif nlOn
    o = quadNLopt(PQ,T,edof,useT); o.U0 = U0;                % nonlinear in-plane shear (X44), edge frames (X80)
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - Kp(free,free),Fp(free),free,nd,m,PQ.ABD,PQ.As,true(m.E,1),edof,o); Up(free) = Uf; Up = Up + U0;
    if useT, [nlinfo,fintNL] = frameBack(nlinfo,fintNL,T); end   % history and internal force in global axes (X80)
else
    Up(free) = Kf\Fl(free); Up = Up + U0;
end
end
