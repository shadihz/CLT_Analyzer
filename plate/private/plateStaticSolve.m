function [Uf,F,tr,nlinfo,fintNL] = plateStaticSolve(P,g,md,K,Kf,F,free,map)
% Module: plate (private)  |  used by: plateSolve
% solution on the free DOF: transient (F scaled to the load at the peak, for the reactions), large deflection, or linear;
% md = mode flags (nlOn, trOn, nlin) from solveMode
tr = []; nlinfo = []; fintNL = []; Ff = F(free);
lastwarn('');
if md.nlin && any(P.NM(:) ~= 0), error('plateSolve:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
nl = {}; if md.trOn && md.nlin, nl = {nlTransient(P.nlin,@(u) nlFree(u,free,g.nd,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof,Kf - K(free,free)))}; end   % X60
if md.trOn
    [tr,Uf,ftp] = plateTransient(P,g,Kf,Ff,free,map,nl{:});
    F = F*ftp;                                    % the load at the time of the peak, for the reactions below
    if md.nlin, U = zeros(g.nd,1); U(free) = Uf; fintNL = plateNLAssemble(U,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof); end   % X64: reactions with the membrane force
elseif md.nlOn
    o = P.nlin; if md.nlSec, o.sec = struct('T',secantTerms(P.sec.R,P.sec.L),'rp',P.sec.ro(P.sec.L.mat(:),:)); end   % nonlinear shear (X43)
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - K(free,free),Ff,free,g.nd,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof,o);
else
    Uf = Kf\Ff;                                   % linear solution (unchanged path)
end
rigidCheck(Uf,lastwarn);
end
