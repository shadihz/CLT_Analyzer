function [Uf,F,tr,nlinfo,fintNL] = plateStaticSolve(P,g,md,K,Kf,F,free,map)
% Module: plate (private)  |  used by: plateSolve
% solution on the free DOF: transient (F scaled to the load at the peak, for the reactions), large deflection, or linear;
% md = mode flags (nlOn, trOn, nlin) from solveMode
tr = []; nlinfo = []; fintNL = []; Ff = F(free);
lastwarn('');
if md.nlOn && any(P.NM(:) ~= 0), error('plateSolve:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
if md.trOn && md.nlin, error('plateSolve:transient','The transient analysis is linear: switch large deflection off.'); end
if md.trOn
    [tr,Uf,ftp] = plateTransient(P,g,Kf,Ff,free,map);
    F = F*ftp;                                    % the load at the time of the peak, for the reactions below
elseif md.nlOn
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - K(free,free),Ff,free,g.nd,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof,P.nlin);
else
    Uf = Kf\Ff;                                   % linear solution (unchanged path)
end
rigidCheck(Uf,lastwarn);
end
