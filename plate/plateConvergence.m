function cv = plateConvergence(P,mult,R,L,Fs)
% PLATECONVERGENCE  mesh-convergence study of a STATIC plate model with Richardson error estimate (roadmap A4).
%   cv = plateConvergence(P,mult)          P = plateSolve input (static), mult = integer subdivision factors, e.g. [1 2 4]
%   cv = plateConvergence(P,mult,R,L,Fs)   also the maximum failure index (R, L from cltAnalyze / makeLaminate, Fs = failure settings)
% Level k subdivides every element of the base mesh into mult(k) x mult(k) elements (nested meshes; a graded mesh keeps its
% grading). The factors must have a constant ratio (1 2 4 or 1 3 9 ...), the finest mesh is limited to 40000 elements.
% Quantities: max |w| and the strain energy W = 1/2 F.u (GLOBAL, accuracy target 2 percent) and the maximum failure index
% (LOCAL, target 5 percent, centroid stresses; it does not converge at singular points: point loads / supports, re-entrant
% cutout corners, so the verdict is then 'not converged' by design). Circular cutouts change their staircase between levels, which
% disturbs the sequence: the estimate is then approximate (cv.note).
% cv fields: mult, nx, ny, nel, dof, h (mean element size), time, name, kind ('global' | 'local'), val (nq x levels),
%            est (nq x 1 struct, see richardsonEstimate), target (relative), pass (logical), note, tt (total time).
% Module: plate (public)  |  used by: <GUI>
if numel(mult) ~= 3 || any(mult ~= round(mult)) || any(mult < 1) || abs(mult(2)/mult(1) - mult(3)/mult(2)) > 1e-12
    error('plateConvergence:mult','mult must be three integers with a constant ratio, for example [1 2 4].');
end
r = mult(2)/mult(1); nx0 = P.nx; ny0 = P.ny; withFI = nargin >= 5;
if nx0*ny0*mult(3)^2 > 40000
    error('plateConvergence:size','The finest mesh would have %d elements (limit 40000). Use a coarser base mesh (about %d x %d at most).', ...
        nx0*ny0*mult(3)^2,floor(200/mult(3)),floor(200/mult(3)));
end
if isfield(P,'xs') && ~isempty(P.xs), xs0 = P.xs(:)'; else, xs0 = linspace(0,P.a,nx0+1); end
if isfield(P,'ys') && ~isempty(P.ys), ys0 = P.ys(:)'; else, ys0 = linspace(0,P.b,ny0+1); end
nl = 3; nq = 2 + withFI;
cv.mult = mult(:)'; cv.nx = zeros(1,nl); cv.ny = cv.nx; cv.nel = cv.nx; cv.dof = cv.nx; cv.h = cv.nx; cv.time = cv.nx;
cv.name = {'max |w| [mm]','strain energy W [N.mm]'}; cv.kind = {'global','global'};
if isfield(P,'nlin') && ~isempty(P.nlin) && isfield(P.nlin,'on') && P.nlin.on, cv.name{2} = 'load work F.u/2 [N.mm]'; end
cv.val = zeros(nq,nl); P.analysis = 'static';
if withFI, cv.name{end+1} = 'max failure index [-]'; cv.kind{end+1} = 'local'; end
tt0 = tic;
for k = 1:nl
    m = mult(k); Pk = P; Pk.nx = nx0*m; Pk.ny = ny0*m; Pk.xs = refineLines(xs0,m); Pk.ys = refineLines(ys0,m);
    t0 = tic; Res = plateSolve(Pk);
    cv.nx(k) = Pk.nx; cv.ny(k) = Pk.ny; cv.nel(k) = Pk.nx*Pk.ny; cv.dof(k) = Res.nd; cv.h(k) = sqrt(P.a*P.b/cv.nel(k));
    cv.val(1,k) = max(abs(Res.w(:)));
    cv.val(2,k) = 0.5*(Res.F(:)'*Res.U(:));
    if withFI
        NM = zeros(6,1); if isfield(Pk,'NM'), NM = Pk.NM; end
        Rec = plateRecover(Res,R,L,Fs,NM); cv.val(3,k) = max(Rec.FImax);
    end
    cv.time(k) = toc(t0);
end
cv.tt = toc(tt0);
cv.est = repmat(richardsonEstimate([1 2 3],2),nq,1);
cv.target = zeros(nq,1); cv.pass = false(nq,1);
for q = 1:nq
    cv.est(q) = richardsonEstimate(cv.val(q,:),r);
    cv.target(q) = 0.02; if strcmp(cv.kind{q},'local'), cv.target(q) = 0.05; end
    cv.pass(q) = (cv.est(q).ok && cv.est(q).err <= cv.target(q) && isempty(cv.est(q).msg)) || ...
        (strcmp(cv.est(q).status,'oscillating') && cv.est(q).bound <= cv.target(q));      % small wobble = within the target
end
cv.note = '';
if isfield(P,'cut') && ~isempty(P.cut) && any(P.cut(:,1) >= 2)
    cv.note = 'A circular or V-notch cutout has a staircase edge that changes between the meshes: the estimates are approximate.';
end
end
