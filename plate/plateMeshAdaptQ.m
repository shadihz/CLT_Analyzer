function [P,ad,Res] = plateMeshAdaptQ(P,target,opt)
% PLATEMESHADAPTQ  error-target mesh on the general meshes (roadmap X7 / X53): solve, estimate the error, new mesh, repeat.
%   [P,ad,Res] = plateMeshAdaptQ(P,target,opt)
%   P       GUI plate input on a general mesh: free outline (P.triOn, plateSolveTri), four-sided plate (P.quadOn, plateSolveSkew)
%           or exact hole / notch mesh (P.mapOn, plateSolveHole); its mesh settings are the start mesh
%   target  relative error in the energy norm (plateErrorQ, Zienkiewicz-Zhu patch recovery), e.g. 0.05
%   opt     optional struct: maxEl (element limit, default 40000), maxIter (rounds, default 6), ratio (four-sided plate: largest /
%           smallest element, default 10)
%   P       the input with the final mesh: P.triField (size field [x y h] of plateTriMesh) and P.tri(1); P.st (parameter lines
%           {s, t}) and P.map; P.map ([n1 n2 nr grade], grading kept);  Res  the linear static result on that mesh
%   ad      as plateMeshAdapt: per round nx, ny, nel, dof, wmax [mm], W [N.mm], eta, time [s]; met, msg, target, lines
% Free outline: new element sizes by the rule of Zienkiewicz and Zhu (1987, eqs. 24-26), each round a new mesh (not nested).
% Four-sided plate: parameter lines graded as on the rectangular grid. Hole mesh: counts scaled by the global error.
% The rounds are LINEAR STATIC; another analysis afterwards uses the final mesh. Singular elements are included in the estimate.
% Module: plate (public)  |  used by: <GUI>, validation
if ~(isscalar(target) && target > 0), error('plateMeshAdaptQ:target','The error target must be a positive number (e.g. 0.05 for 5 %%).'); end
kind = find([isfield(P,'triOn') && P.triOn, isfield(P,'quadOn') && P.quadOn, isfield(P,'mapOn') && P.mapOn],1);
if isempty(kind), error('plateMeshAdaptQ:mesh','No general mesh (free outline, four-sided plate, exact hole mesh): use plateMeshAdapt on the rectangular grid.'); end
o = struct('maxEl',40000,'maxIter',6,'ratio',10);
if nargin > 2, f = fieldnames(opt); for k = 1:numel(f), o.(f{k}) = opt.(f{k}); end, end
if kind == 2 && (~isfield(P,'st') || isempty(P.st)), P.st = {linspace(0,1,P.map(1) + 1),linspace(0,1,P.map(2) + 1)}; end
ad = struct('nx',[],'ny',[],'nel',[],'dof',[],'wmax',[],'W',[],'eta',[],'time',[],'met',false,'msg','','target',target,'lines',{{}});
for it = 1:o.maxIter
    Pk = P; Pk.analysis = 'static'; if isfield(Pk,'nlin'), Pk.nlin.on = false; end
    t0 = tic; [~,mp] = convSizeQ(Pk); [Res,ad.nx(it),ad.ny(it)] = convSolveQ(Pk,mp,1); [eta,etaG] = plateErrorQ(Pk,Res);
    ad.nel(it) = Res.mesh.E; ad.dof(it) = Res.nd; ad.wmax(it) = max(abs(Res.w(:)));
    ad.W(it) = 0.5*(Res.F(:)'*Res.U(:)); ad.eta(it) = etaG; ad.time(it) = toc(t0);
    if etaG <= target, ad.met = true; ad.msg = sprintf('target met in round %d',it); break; end
    if it == o.maxIter, ad.msg = sprintf('target NOT met: round limit (%d) reached',o.maxIter); break; end
    [P,grew] = adaptMeshQ(kind,P,Res.mesh,eta,etaG,target,o);
    if ~grew, ad.msg = sprintf('target NOT met: element limit (%d) reached',o.maxEl); break; end
end
ad.lines = adaptReport(ad,'Zienkiewicz-Zhu patch recovery', ...
    '  Singular points (re-entrant corners, point loads) are included: their elements get the smallest sizes. Free outline: each round is a new mesh (not nested).');
end
