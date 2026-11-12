function [P,ad,Res] = plateMeshAdapt(P,target,opt)
% PLATEMESHADAPT  error-driven grid mesh (roadmap B6 level 2): solve, estimate the error, regrade and refine the node lines, repeat.
%   [P,ad,Res] = plateMeshAdapt(P,target,opt)
%   P       plateSolve input on the rectangular grid; its nx, ny (and xs, ys if set) are the start mesh
%   target  relative error in the energy norm (plateErrorIndicator), e.g. 0.05
%   opt     optional struct: maxEl (element limit, default 40000), maxIter (rounds, default 6), ratio (largest / smallest element, default 10)
%   P       the input with the final nx, ny, xs, ys;  Res  the linear static result on that mesh
%   ad      per round: nx, ny, nel, dof, wmax [mm], W strain energy [N.mm], eta (estimate), time [s];
%           met (logical), msg, target, lines (report text)
% Each round sizes the columns and the rows of elements separately: every column (row) gets the same share of the error
% (bilinear elements, error ~ size), and the element counts grow by the factor the global estimate asks for (1.2 to 2 per
% direction). The rounds are LINEAR STATIC; a large-deflection or eigenvalue analysis afterwards uses the final mesh.
% Module: plate (public)  |  used by: <GUI>
if (isfield(P,'mapOn') && P.mapOn) || (isfield(P,'quadOn') && P.quadOn)
    error('plateMeshAdapt:mesh','The adaptive mesh works on the rectangular grid only, not on the mapped hole mesh or the four-sided outline.');
end
o = struct('maxEl',40000,'maxIter',6,'ratio',10);
if nargin > 2, f = fieldnames(opt); for k = 1:numel(f), o.(f{k}) = opt.(f{k}); end, end
if ~isfield(P,'xs') || isempty(P.xs), P.xs = linspace(0,P.a,P.nx + 1); end
if ~isfield(P,'ys') || isempty(P.ys), P.ys = linspace(0,P.b,P.ny + 1); end
ad = struct('nx',[],'ny',[],'nel',[],'dof',[],'wmax',[],'W',[],'eta',[],'time',[],'met',false,'msg','','target',target,'lines',{{}});
for it = 1:o.maxIter
    Pk = P; Pk.analysis = 'static'; if isfield(Pk,'nlin'), Pk.nlin.on = false; end
    t0 = tic; Res = plateSolve(Pk); [eta,etaG] = plateErrorIndicator(Pk,Res);
    ad.nx(it) = P.nx; ad.ny(it) = P.ny; ad.nel(it) = P.nx*P.ny; ad.dof(it) = Res.nd; ad.wmax(it) = max(abs(Res.w(:)));
    ad.W(it) = 0.5*(Res.F(:)'*Res.U(:)); ad.eta(it) = etaG; ad.time(it) = toc(t0);
    if etaG <= target, ad.met = true; ad.msg = sprintf('target met in round %d',it); break; end
    if it == o.maxIter, ad.msg = sprintf('target NOT met: round limit (%d) reached',o.maxIter); break; end
    n = adaptCount([P.nx P.ny],@prod,etaG,target,o.maxEl);
    if prod(n) <= P.nx*P.ny, ad.msg = sprintf('target NOT met: element limit (%d) reached',o.maxEl); break; end
    t = adaptLines({P.xs,P.ys},reshape(eta.^2,P.nx,P.ny),n,o.ratio);
    P.nx = n(1); P.ny = n(2); P.xs = t{1}; P.ys = t{2};
end
ad.lines = adaptReport(ad,'recovery estimate', ...
    '  Elements next to point loads, point supports, cutout corners and notch roots are left out of the estimate (singular, accuracy policy item 2).');
end
