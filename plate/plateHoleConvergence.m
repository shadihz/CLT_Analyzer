function cv = plateHoleConvergence(P,mult,R,L,Fs)
% PLATEHOLECONVERGENCE  mesh-convergence study on the mapped hole mesh with Richardson error estimate (roadmap B3, accuracy policy).
%   cv = plateHoleConvergence(P,mult,R,L,Fs)   P = plateSolveHole input, mult = three integer factors with a constant ratio (e.g. [1 2 4]) that
%   multiply the numbers of elements per sector and the radial layers (free outline, P.triOn: they divide the element size P.tri(1)); R, L, Fs optional (maximum failure index added when given).
% Same result fields as plateConvergence (mult, nx, ny, nel, dof, h, time, name, kind, val, est, target, pass, note, tt); nx = elements around
% the hole, ny = radial layers. Because the geometry of the mapped mesh is exact on every level, the sequence is clean (no staircase note).
% Module: plate (public)  |  used by: <GUI>
if numel(mult) ~= 3 || any(mult ~= round(mult)) || any(mult < 1) || abs(mult(2)/mult(1) - mult(3)/mult(2)) > 1e-12
    error('plateHoleConvergence:mult','mult must be three integers with a constant ratio, for example [1 2 4].');
end
withFI = nargin >= 5; r = mult(2)/mult(1); [nel0,mp,note] = convSizeQ(P);
if nel0*mult(3)^2 > 40000, error('plateHoleConvergence:size','The finest mesh would have %d elements (limit 40000): use a coarser base mesh.',nel0*mult(3)^2); end
nl = 3; nq = 2 + withFI; cv.mult = mult(:)'; cv.nx = zeros(1,nl); cv.ny = cv.nx; cv.nel = cv.nx; cv.dof = cv.nx; cv.h = cv.nx; cv.time = cv.nx;
cv.name = {'max |w| [mm]','strain energy W [N.mm]'}; cv.kind = {'global','global'}; cv.val = zeros(nq,nl);
if withFI, cv.name{end+1} = 'max failure index [-]'; cv.kind{end+1} = 'local'; end
tt0 = tic;
for k = 1:nl
    t0 = tic; [Res,cv.nx(k),cv.ny(k)] = convSolveQ(P,mp,mult(k));
    cv.nel(k) = Res.mesh.E; cv.dof(k) = Res.nd; cv.h(k) = sqrt(P.a*P.b/cv.nel(k));
    cv.val(1,k) = max(abs(Res.w(:))); cv.val(2,k) = 0.5*(Res.F(:)'*Res.U(:));
    if withFI
        NM = zeros(6,1); if isfield(P,'NM'), NM = P.NM; end
        Rec = plateRecover(Res,R,L,Fs,NM); cv.val(3,k) = max(Rec.FImax);
    end
    cv.time(k) = toc(t0);
end
cv.tt = toc(tt0); cv = convergenceTargets(cv,r);
cv.note = note;
end
