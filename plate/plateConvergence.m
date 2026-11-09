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
% Steps (plate/private): convCheck, convBaseLines, convSetup, convLevel per level, convergenceTargets.
convCheck(mult,P.nx,P.ny);
r = mult(2)/mult(1); nx0 = P.nx; ny0 = P.ny; fi = {}; if nargin >= 5, fi = {R,L,Fs}; end
[xs0,ys0] = convBaseLines(P);
cv = convSetup(P,mult,~isempty(fi)); P.analysis = 'static';
tt0 = tic;
for k = 1:3
    m = mult(k); Pk = P; Pk.nx = nx0*m; Pk.ny = ny0*m; Pk.xs = refineLines(xs0,m); Pk.ys = refineLines(ys0,m);
    cv = convLevel(cv,k,Pk,P,fi);
end
cv.tt = toc(tt0);
cv = convergenceTargets(cv,r);                                    % Richardson estimates against the targets
cv.note = '';
if isfield(P,'cut') && ~isempty(P.cut) && any(P.cut(:,1) >= 2)
    cv.note = 'A circular or V-notch cutout has a staircase edge that changes between the meshes: the estimates are approximate.';
end
end
