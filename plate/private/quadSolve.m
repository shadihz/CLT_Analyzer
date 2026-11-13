function [Up,m,nlOn,nlinfo,fintNL,tr] = quadSolve(PQ,m,Kf,Kp,Fp,free,edof,useT,nd,T)
% Module: plate (private)  |  used by: plateSolveQ
% solution in the edge frames Up: linear, transient (PQ.analysis = 'transient', PQ.trans as plateSolve; tr = plateNewmark history, Up at
% the peak), or large deflection (von Karman; not with inclined constraints or hygrothermal loads; also transient, roadmap X60).
% m gains the precomputed geometry m.pre on the large-deflection path
lastwarn(''); Up = zeros(nd,1); nlOn = nlinRequested(PQ); nlinfo = []; fintNL = []; tr = [];
trOn = isfield(PQ,'analysis') && strcmp(PQ.analysis,'transient');
nl = {};
if nlOn, m = nlPrepQ(PQ,m,useT); nl = {nlTransient(PQ.nlin,@(u) nlFree(u,free,nd,m,PQ.ABD,PQ.As,true(m.E,1),edof,Kf - Kp(free,free)))}; end
if trOn
    [Up(free),tr] = quadTransient(PQ,m,Kf,Fp,free,T,nl{:});
    if nlOn, fintNL = plateNLAssembleQ(Up,m,PQ.ABD,PQ.As,true(m.E,1),edof); end   % X64: reactions with the membrane force
elseif nlOn
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - Kp(free,free),Fp(free),free,nd,m,PQ.ABD,PQ.As,true(m.E,1),edof,PQ.nlin); Up(free) = Uf;
else
    Up(free) = Kf\Fp(free);
end
end
