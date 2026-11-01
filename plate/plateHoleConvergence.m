function cv = plateHoleConvergence(P,mult,R,L,Fs)
% PLATEHOLECONVERGENCE  mesh-convergence study on the mapped hole mesh with Richardson error estimate (roadmap B3, accuracy policy).
%   cv = plateHoleConvergence(P,mult,R,L,Fs)   P = plateSolveHole input, mult = three integer factors with a constant ratio (e.g. [1 2 4]) that
%   multiply the numbers of elements per sector and the radial layers; R, L, Fs optional (maximum failure index added when given).
% Same result fields as plateConvergence (mult, nx, ny, nel, dof, h, time, name, kind, val, est, target, pass, note, tt); nx = elements around
% the hole, ny = radial layers. Because the geometry of the mapped mesh is exact on every level, the sequence is clean (no staircase note).
% Module: plate (public)  |  used by: <GUI>
if numel(mult) ~= 3 || any(mult ~= round(mult)) || any(mult < 1) || abs(mult(2)/mult(1) - mult(3)/mult(2)) > 1e-12
    error('plateHoleConvergence:mult','mult must be three integers with a constant ratio, for example [1 2 4].');
end
withFI = nargin >= 5; r = mult(2)/mult(1); mp = P.map(:)'; if numel(mp) < 4, mp(4) = 0; end
quadOut = isfield(P,'quadOn') && P.quadOn;                       % four-sided outline: map = [nx ny], plateSolveSkew
nel0 = 2*(mp(1) + mp(2))*mp(3); if quadOut, nel0 = mp(1)*mp(2); elseif ~isempty(P.cut) && P.cut(1,1) == 3, nel0 = (2*mp(1) + mp(2))*mp(3); end
if nel0*mult(3)^2 > 40000, error('plateHoleConvergence:size','The finest mesh would have %d elements (limit 40000): use a coarser base mesh.',nel0*mult(3)^2); end
nl = 3; nq = 2 + withFI; cv.mult = mult(:)'; cv.nx = zeros(1,nl); cv.ny = cv.nx; cv.nel = cv.nx; cv.dof = cv.nx; cv.h = cv.nx; cv.time = cv.nx;
cv.name = {'max |w| [mm]','strain energy W [N.mm]'}; cv.kind = {'global','global'}; cv.val = zeros(nq,nl);
if withFI, cv.name{end+1} = 'max failure index [-]'; cv.kind{end+1} = 'local'; end
tt0 = tic;
for k = 1:nl
    m = mult(k); Pk = P; Pk.map = [mp(1:3)*m mp(4)]; t0 = tic;
    if quadOut, Pk.map = mp(1:2)*m; Res = plateSolveSkew(Pk); cv.nx(k) = Pk.map(1); cv.ny(k) = Pk.map(2); else, Res = plateSolveHole(Pk); cv.nx(k) = Res.mesh.E/Pk.map(3); cv.ny(k) = Pk.map(3); end
    cv.nel(k) = Res.mesh.E; cv.dof(k) = Res.nd; cv.h(k) = sqrt(P.a*P.b/cv.nel(k));
    cv.val(1,k) = max(abs(Res.w(:))); cv.val(2,k) = 0.5*(Res.F(:)'*Res.U(:));
    if withFI
        NM = zeros(6,1); if isfield(Pk,'NM'), NM = Pk.NM; end
        Rec = plateRecover(Res,R,L,Fs,NM); cv.val(3,k) = max(Rec.FImax);
    end
    cv.time(k) = toc(t0);
end
cv.tt = toc(tt0); cv.est = repmat(richardsonEstimate([1 2 3],2),nq,1); cv.target = zeros(nq,1); cv.pass = false(nq,1);
for q = 1:nq
    cv.est(q) = richardsonEstimate(cv.val(q,:),r);
    cv.target(q) = 0.02; if strcmp(cv.kind{q},'local'), cv.target(q) = 0.05; end
    cv.pass(q) = (cv.est(q).ok && cv.est(q).err <= cv.target(q) && isempty(cv.est(q).msg)) || ...
        (strcmp(cv.est(q).status,'oscillating') && cv.est(q).bound <= cv.target(q));
end
cv.note = 'Mapped / quadrilateral mesh: the hole is exact on every level, so the estimates are clean. The failure index at the clamped edge or at the hole edge may still not converge.';
end
