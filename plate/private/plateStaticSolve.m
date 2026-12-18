function [Uf,F,tr,nlinfo,fintNL,Ufix] = plateStaticSolve(P,g,md,K,Kf,F,free,map,U0,Fm)
% Module: plate (private)  |  used by: plateSolve
% solution on the free DOF: transient (F scaled to the load at the peak, for the reactions), large deflection, or linear;
% md = mode flags (nlOn, trOn, nlin) from solveMode; U0 prescribed displacement (X96; Ufix = U0 at the reported load factor), Fm load
% vector with the prescribed multi-point penalties (mpcPrescribed). Linear: the prescribed motion enters as the load -K U0; large
% deflection: U0 enters the internal force (scaled with the load factor)
tr = []; nlinfo = []; fintNL = []; Ufix = U0; Fl = Fm - ~md.nlin*(K*U0); Ff = Fl(free);
lastwarn('');
if md.nlin && any(P.NM(:) ~= 0), error('plateSolve:nlThermal','The nonlinear (large-deflection) analysis does not support hygrothermal loads yet.'); end
nl = {}; if md.trOn && md.nlin, nl = {nlTransient(P.nlin,@(u,ft) nlFree(u,free,g.nd,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof,Kf - K(free,free),ft*U0))}; end   % X60
if md.trOn
    [tr,Uf,ftp] = plateTransient(P,g,Kf,Ff,free,map,U0,K*U0,nl{:});
    Fw = 0; if isfield(P.trans,'Fw'), Fw = P.trans.Fw; end
    F = (F - Fw)*ftp + Fw; Ufix = U0*ftp; tr.U0 = U0;   % the load at the time of the peak (the weight constant, X105), for the reactions below
    if md.nlin, U = Ufix; U(free) = Uf; fintNL = plateNLAssemble(U,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof); end   % X64: reactions with the membrane force
elseif md.nlOn
    o = P.nlin; o.U0 = U0; if md.nlSec, o.sec = secantLaw(P.sec); end   % nonlinear shear (X43)
    [Uf,nlinfo,fintNL] = plateNLSolve(Kf - K(free,free),Ff,free,g.nd,g.mesh,P.ABD,P.As,g.aE(:) > 0,g.edof,o);
    F = F*nlinfo.lambda(end);                     % the load of the last step (an arc-length path may end below the full load, X91; 1 otherwise)
else
    Uf = Kf\Ff;                                   % linear solution (unchanged path)
end
rigidCheck(Uf,lastwarn);
end
