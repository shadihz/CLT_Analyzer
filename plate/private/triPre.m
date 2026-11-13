function pre = triPre(m,PQ)
% Module: plate (private)  |  used by: plateQuadPre
% nonlinear-assembly data of a triangle mesh (roadmap X63): w is linear on a 3-node triangle, so the von Karman strain and the
% in-plane strain are constant and the MITC3+ bubble curvature integrates to zero: one centroid point with weight A carries
% membrane, bending and the nonlinear terms; pre.Kx = linear element stiffness (MITC3 tied shear, MITC3+ condensed bubble) minus
% that centroid part, a constant matrix the assembly adds
[C,elemFn] = quadElementType(m); E = m.E; nd = 15; sl = quadSurfaceLoads(PQ); tol = 1e-9*max(m.a,m.b);
pre.B = zeros(6,nd,E); pre.Bs = zeros(2,nd,E); pre.Gm = zeros(2,nd,E); pre.w = zeros(E,1); pre.Kx = zeros(nd,nd,E); pre.cG = zeros(E,nd,2);
for e = 1:E
    xy = m.X(C(e,:),:); [B,~,A] = plateT3B(xy,1/3,1/3); G = zeros(2,nd); G(1,3:5:nd) = B(1,1:5:nd); G(2,3:5:nd) = B(2,2:5:nd);
    pre.B(:,:,e) = B; pre.Gm(:,:,e) = G; pre.w(e) = A; pre.cG(e,:,1) = G(1,:); pre.cG(e,:,2) = G(2,:);
    pre.Kx(:,:,e) = elemFn(xy,PQ,zeros(6,1),sl,tol) - A*(B'*PQ.ABD*B);
end
pre.cB = pre.B;
end
