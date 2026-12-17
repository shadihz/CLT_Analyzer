function [amode,isR,nlin,nlOn,trOn,secOn,nlSec] = solveMode(P)
% Module: plate (private)  |  used by: plateSolve
% analysis mode of a plateSolve input: amode (static, modal, buckle, transient), isR (refined zigzag theory), nlin (large deflection
% requested), nlOn (large-deflection static path), trOn (transient), secOn (nonlinear in-plane shear, static, linear geometry: the E9
% path), nlSec (nonlinear in-plane shear with large deflection, roadmap X43: the plateNLSolve path);
% RZT is refused outside the linear static analysis
amode = 'static'; if isfield(P,'analysis'), amode = P.analysis; end
nlin = nlinRequested(P);
isR = isfield(P,'theory') && strcmpi(P.theory,'rzt');     % refined zigzag theory (roadmap D5): psix, psiy per node in a block after the 5*nn DOF; P.rzt = rztStiffness
if isR && (~strcmp(amode,'static') || nlin)
    error('plateSolve:theory','The refined zigzag theory (RZT) is available for the linear static analysis only (not for natural frequencies, buckling or large deflection yet): choose first-order shear (FSDT) as the plate theory on the Analysis tab for those.');
end
nlOn = strcmp(amode,'static') && nlin; trOn = strcmp(amode,'transient');
secOn = secantMode(P,amode,isR); nlSec = secOn && nlOn; secOn = secOn && ~nlOn;
if hasZones(P) && (isR || nlin || secOn || nlSec || ~any(strcmp(amode,{'static','buckle'})) || (isfield(P,'NM') && any(P.NM(:))))
    error('plateSolve:zones','Laminate zones (X33) work with the linear static and buckling analyses of the rectangular grid, without hygrothermal loads, nonlinear shear or RZT.');
end
end
