function [P,ad,Res] = adaptLoop(P,target,opt,roundFn,stepFn)
% Module: plate (private)  |  used by: plateMeshAdapt, plateMeshAdaptQ
% rounds of an adaptive mesh: [Res,eta,etaG,nx,ny] = roundFn(Pk) solves linear static and estimates the error (nx * ny = elements),
% [P,grew] = stepFn(P,Res,eta,etaG,o) sets the next mesh (grew = false: the element limit allows no larger mesh); opt overrides
% maxEl (default 40000), maxIter (6) and ratio (10)
o = struct('maxEl',40000,'maxIter',6,'ratio',10);
f = fieldnames(opt); for k = 1:numel(f), o.(f{k}) = opt.(f{k}); end
ad = struct('nx',[],'ny',[],'nel',[],'dof',[],'wmax',[],'W',[],'eta',[],'time',[],'met',false,'msg','','target',target,'lines',{{}});
for it = 1:o.maxIter
    Pk = P; Pk.analysis = 'static'; if isfield(Pk,'nlin'), Pk.nlin.on = false; end
    t0 = tic; [Res,eta,etaG,ad.nx(it),ad.ny(it)] = roundFn(Pk);
    ad.nel(it) = ad.nx(it)*ad.ny(it); ad.dof(it) = Res.nd; ad.wmax(it) = max(abs(Res.w(:)));
    ad.W(it) = 0.5*(Res.F(:)'*Res.U(:)); ad.eta(it) = etaG; ad.time(it) = toc(t0);
    if etaG <= target, ad.met = true; ad.msg = sprintf('target met in round %d',it); break; end
    if it == o.maxIter, ad.msg = sprintf('target NOT met: round limit (%d) reached',o.maxIter); break; end
    [Pn,grew] = stepFn(P,Res,eta,etaG,o);
    if ~grew, ad.msg = sprintf('target NOT met: element limit (%d) reached',o.maxEl); break; end
    P = Pn;                                           % P stays the mesh of Res when the limit stops the rounds
end
end
