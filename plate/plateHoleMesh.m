function m = plateHoleMesh(a,b,cx,cy,r,n1,n2,nr,grade)
% PLATEHOLEMESH  quadrilateral mesh of the rectangle a x b with a circular hole (cx,cy,r) that follows the circle exactly (roadmap B3).
%   m = plateHoleMesh(a,b,cx,cy,r,n1,n2,nr,grade)  polar-to-rectangle (O-grid) mapping: n1 elements along each x side, n2 along each y side,
%   nr radial layers (nr + 1 node rings), grade > 0 clusters the layers at the hole (0 = equal). The hole must lie inside the plate.
%   m = plateQuadMesh result plus m.nth (nodes around the hole) and m.hole = [cx cy r]; nodes are numbered ring by ring (around the
%   hole, node (i,j) = (i-1)*(nr+1) + j with j = 1 at the hole and j = nr + 1 on the plate boundary).
% Elements next to a plate corner have angles near 45 degrees; a hole far from the centre gives slender elements (see m.minAngle).
% Module: plate (public)  |  used by: validation, <GUI>
if nargin < 9, grade = 0; end
corners = [a 0; a b; 0 b; 0 0]; ang = mod(atan2(corners(:,2) - cy,corners(:,1) - cx),2*pi);          % BR, TR, TL, BL
seq = [ang(4) ang(1) ang(2) ang(3) ang(4) + 2*pi];                                                   % BL -> BR -> TR -> TL -> BL, counter-clockwise
for k = 2:4, seq(k) = mod(seq(k) - seq(1),2*pi) + seq(1); end
counts = [n1 n2 n1 n2]; th = zeros(0,1);
for k = 1:4, tt = linspace(seq(k),seq(k+1),counts(k) + 1)'; th = [th; tt(1:end-1)]; end %#ok<AGROW>
nth = numel(th); d = [cos(th) sin(th)]; tx = inf(nth,1); ty = inf(nth,1);
ip = d(:,1) > 1e-14; im = d(:,1) < -1e-14; tx(ip) = (a - cx)./d(ip,1); tx(im) = (0 - cx)./d(im,1);
jp = d(:,2) > 1e-14; jm = d(:,2) < -1e-14; ty(jp) = (b - cy)./d(jp,2); ty(jm) = (0 - cy)./d(jm,2);
rho = min(tx,ty); jj = (0:nr)'/nr; if grade == 0, s = jj; else, s = (exp(grade*jj) - 1)/(exp(grade) - 1); end
X = zeros(nth*(nr+1),2);
for i = 1:nth, X((i-1)*(nr+1) + (1:nr+1),:) = [cx cy] + (r + s*(rho(i) - r)).*d(i,:); end
quads = zeros(nth*nr,4); e = 0;
for i = 1:nth
    i2 = mod(i,nth) + 1;
    for j = 1:nr, e = e + 1; quads(e,:) = [(i-1)*(nr+1) + j, (i-1)*(nr+1) + j + 1, (i2-1)*(nr+1) + j + 1, (i2-1)*(nr+1) + j]; end
end
m = plateQuadMesh(X,quads); m.nth = nth; m.hole = [cx cy r]; m.nr = nr;
end
