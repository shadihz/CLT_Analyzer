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
    g = min(max(etaG/target,1.2),2); nx = ceil(P.nx*g); ny = ceil(P.ny*g);
    if nx*ny > o.maxEl, s = sqrt(o.maxEl/(P.nx*P.ny)); nx = floor(P.nx*s); ny = floor(P.ny*s); end
    if nx*ny <= P.nx*P.ny, ad.msg = sprintf('target NOT met: element limit (%d) reached',o.maxEl); break; end
    e2 = reshape(eta.^2,P.nx,P.ny); t = {P.xs,P.ys}; ce = {sum(e2,2),sum(e2,1)}; n = [nx ny];
    for k = 1:2
        rho = ce{k}(:)'.^(1/3)./diff(t{k});              % equal error per element: size ~ (error density)^(-1/3)
        if max(rho) > 0, rho = max(rho,max(rho)/o.ratio); else, rho = ones(size(rho)); end
        t{k} = equiLines(t{k},rho,n(k));
    end
    P.nx = nx; P.ny = ny; P.xs = t{1}; P.ys = t{2};
end
ad.lines = {sprintf('ADAPTIVE MESH (error target %g %% in the energy norm, recovery estimate; linear static rounds): %s',100*target,ad.msg)};
for k = 1:numel(ad.eta)
    ad.lines{end+1} = sprintf('  round %d: %d x %d = %d elements, %d DOF, max |w| = %.5g mm, strain energy %.5g N.mm, estimated error %.2f %%', ...
        k,ad.nx(k),ad.ny(k),ad.nel(k),ad.dof(k),ad.wmax(k),ad.W(k),100*ad.eta(k)); %#ok<AGROW>
end
ad.lines{end+1} = '  Elements next to point loads, point supports, cutout corners and notch roots are left out of the estimate (singular, accuracy policy item 2).';
end
