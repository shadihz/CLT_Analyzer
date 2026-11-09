function cv = convSetup(P,mult,withFI)
% Module: plate (private)  |  used by: plateConvergence
% empty convergence record for three levels: quantity names and kinds (load work for large deflection, failure index if asked)
nl = 3; nq = 2 + withFI;
cv.mult = mult(:)'; cv.nx = zeros(1,nl); cv.ny = cv.nx; cv.nel = cv.nx; cv.dof = cv.nx; cv.h = cv.nx; cv.time = cv.nx;
cv.name = {'max |w| [mm]','strain energy W [N.mm]'}; cv.kind = {'global','global'};
if nlinRequested(P), cv.name{2} = 'load work F.u/2 [N.mm]'; end
cv.val = zeros(nq,nl);
if withFI, cv.name{end+1} = 'max failure index [-]'; cv.kind{end+1} = 'local'; end
end
