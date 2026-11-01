function m = plateNotchMesh(a,b,xt,yt,alpha,rho,nf,na,nr,grade,edge)
% PLATENOTCHMESH  quadrilateral mesh of the rectangle a x b with a symmetric V-notch that follows flanks and root exactly (roadmap B7 step 2).
%   m = plateNotchMesh(a,b,xt,yt,alpha,rho,nf,na,nr,grade,edge)  geometry as plateNotchOutline (edge optional), rho > 0. nf elements along each flank, na around the root,
%   nr layers from the notch to the rest of the outline, grade > 0 clusters the layers at the root (fading to uniform at the mouth, to avoid slender flank elements).
%   Rays join the notch to the outline, so node (i,j) = (i-1)*(nr+1) + j with j = 1 on the notch; element e = (i-1)*nr + j.
%   m = plateQuadMesh result plus m.nth (nodes along the notch), m.nr, m.notch (plateNotchOutline result).
% Module: plate (public)  |  used by: plateSolveHole, validation
if nargin < 10, grade = 0; end
if nargin < 11, edge = []; end
if ~(rho > 0), error('plateNotchMesh:rho','The conforming mesh needs a root radius > 0: a mathematically sharp tip has no finite stress.'); end
g = plateNotchOutline(a,b,xt,yt,alpha,rho,edge); C = g.C;
ratio = max(norm(g.M2 - g.tg2)/nf/(rho*max(deg2rad(180 - alpha),0.1)/na),1);    % flank elements shrink towards the root element size
q = ratio^(1/max(nf - 1,1)); tf = [0; cumsum(q.^-(0:nf-1)')]; tf = tf/tf(end);
th = deg2rad(linspace(alpha/2,180 - alpha/2,na + 1))';
inner = [g.M2 + tf(1:end-1).*(g.tg2 - g.M2); g.ct + rho*(cos(th).*g.tE + sin(th).*g.nA); g.tg1 + (1 - flipud(tf(1:end-1))).*(g.M1 - g.tg1)];
outer = [C(2,:) + (0:nf-1)'/nf.*(C(3,:) - C(2,:)); C(3,:) + (0:na-1)'/na.*(C(4,:) - C(3,:)); C(4,:) + (0:nf)'/nf.*(C(1,:) - C(4,:))];
nth = size(inner,1); jj = (0:nr)'/nr; X = zeros(nth*(nr+1),2);
dT = sqrt(sum((inner - g.tip).^2,2)); wg = 1 - dT/max(dT);
for i = 1:nth
    gi = grade*wg(i); if gi < 1e-6, s = jj; else, s = (exp(gi*jj) - 1)/(exp(gi) - 1); end
    X((i-1)*(nr+1) + (1:nr+1),:) = inner(i,:) + s.*(outer(i,:) - inner(i,:));
end
quads = zeros((nth-1)*nr,4); e = 0;
for i = 1:nth-1
    for j = 1:nr, e = e + 1; quads(e,:) = [(i-1)*(nr+1) + j, (i-1)*(nr+1) + j + 1, i*(nr+1) + j + 1, i*(nr+1) + j]; end
end
m = plateQuadMesh(X,quads); m.nth = nth; m.nr = nr; m.notch = g;
end
