function pre = plateQuadPre(m,PQ)
% Module: plate (private)  |  used by: plateSolveQ
% geometry data of a quadrilateral mesh that the nonlinear assembly needs at every iteration, computed once: for each Gauss point k
% B (6 x nd x E), Bs (2 x nd x E), Gm (2 x nd x E: rows w,x and w,y of the transverse displacement) and the weights w (E x ng: Gauss
% weight times det J); at the element centres cB (6 x nd x E) and cG (E x nd x 2). The shape-function derivatives sit in the u,x and
% v,y entries of B. 4-node: 2 x 2 points, nd = 20; 9-node (roadmap X50): 3 x 3 points, nd = 45.
[C,~] = quadElementType(m); nn = size(C,2); nd = 5*nn; E = m.E;
if nn == 3, pre = triPre(m,PQ); return; end   % triangles: centroid point and a constant element matrix (X63)
if nn == 9, g = sqrt(3/5)*[-1 0 1]; gw = [5 8 5]/9; Bf = @plateQ9B; else, g = [-1 1]/sqrt(3); gw = [1 1]; Bf = @plateQuadB; end
[gx,gy] = ndgrid(g,g); [wx,wy] = ndgrid(gw,gw); pts = [gx(:) gy(:); 0 0]; wt = wx(:).*wy(:); ng = numel(wt);
pre.B = zeros(6,nd,E,ng); pre.Bs = zeros(2,nd,E,ng); pre.Gm = zeros(2,nd,E,ng); pre.w = zeros(E,ng);
pre.cB = zeros(6,nd,E); pre.cG = zeros(E,nd,2);
for e = 1:E
    xy = m.X(C(e,:),:);
    for k = 1:ng + 1
        [B,Bs,dJ] = Bf(xy,pts(k,1),pts(k,2)); G = zeros(2,nd);
        G(1,3:5:nd) = B(1,1:5:nd); G(2,3:5:nd) = B(2,2:5:nd);
        if k <= ng
            pre.B(:,:,e,k) = B; pre.Bs(:,:,e,k) = Bs; pre.w(e,k) = wt(k)*dJ; pre.Gm(:,:,e,k) = G;
        else
            pre.cB(:,:,e) = B; pre.cG(e,:,1) = G(1,:); pre.cG(e,:,2) = G(2,:);
        end
    end
end
end
