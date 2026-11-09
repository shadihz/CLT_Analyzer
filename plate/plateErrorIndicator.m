function [eta,etaG,skip] = plateErrorIndicator(P,Res)
% PLATEERRORINDICATOR  recovery-based (Zienkiewicz-Zhu) discretisation error estimate of a plate result on a grid mesh (roadmap B6 level 2).
%   [eta,etaG,skip] = plateErrorIndicator(P,Res)     P = plateSolve input, Res = its result
%   eta   E x 1 error of each element in the energy norm [sqrt(N.mm)]: its resultants [N; M] (constant per element) against the
%         field recovered by averaging them at the nodes, measured with the laminate compliance inv(ABD) at the four corners
%   etaG  global relative error sqrt(sum eta^2 / (sum eta^2 + U*)), U* = energy of the recovered field
%   skip  E x 1 logical: elements within 2 element sizes of a singular location (point load, point support, cutout corner,
%         V-notch root; plateSingularities). Their error does not fall with refinement (accuracy policy item 2): eta = 0 there.
% Removed elements (cutouts) have eta = 0. Transverse shear is not included.
% Module: plate (public)  |  used by: plateMeshAdapt
if isfield(Res,'quad') && Res.quad, error('plateErrorIndicator:mesh','The error indicator works on grid meshes (plateSolve) only.'); end
m = Res.mesh; E = m.E; nn = numel(Res.X);
act = true(E,1); if isfield(Res,'active'), act = logical(Res.active(:)); end
if isfield(Res,'e6c'), e6 = Res.e6c; else, e6 = plateElemStrain(Res.U(Res.edof),m); end
NM = zeros(6,1); if isfield(P,'NM'), NM = P.NM; end
s = e6*P.ABD' - NM(:)';                                   % E x 6 resultants [N; M]
nod = m.nodes(act,:); cnt = accumarray(nod(:),1,[nn 1]); sn = zeros(nn,6);
for c = 1:6, sn(:,c) = accumarray(nod(:),repmat(s(act,c),4,1),[nn 1])./max(cnt,1); end
C = inv(P.ABD); e2 = zeros(E,1); u2 = zeros(E,1);
for i = 1:4
    si = sn(m.nodes(:,i),:); d = si - s;
    e2 = e2 + sum((d*C).*d,2)/4; u2 = u2 + sum((si*C).*si,2)/4;   %#ok<MINV> one inverse serves both quadratic forms of every node
end
area = m.dxE.*m.dyE; e2 = e2.*area; u2 = u2.*area;
skip = false(E,1); sg = plateSingularities(P,Res);
for k = find(~strcmp({sg.type},'circular hole'))
    skip = skip | hypot(m.xcE - sg(k).x,m.ycE - sg(k).y) <= 2*max(m.dxE,m.dyE);
end
e2(~act | skip) = 0; u2(~act) = 0;
eta = sqrt(e2); etaG = 0;
if sum(e2) > 0, etaG = sqrt(sum(e2)/(sum(e2) + sum(u2))); end
end
