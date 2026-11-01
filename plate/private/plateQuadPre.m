function pre = plateQuadPre(m)
% Module: plate (private)  |  used by: plateSolveQ
% geometry data of a quadrilateral mesh that the nonlinear assembly needs at every iteration, computed once: for each of the four Gauss
% points B (6 x 20 x E), Bs (2 x 20 x E), Gm (2 x 20 x E: rows w,x and w,y of the transverse displacement) and the weights dJ (E x 4);
% at the element centres cB (6 x 20 x E) and cG (E x 20 x 2). The shape-function derivatives sit in the u,x and v,y entries of B.
E = m.E; g = 1/sqrt(3); pts = [-g -g; g -g; g g; -g g; 0 0]; pre.B = zeros(6,20,E,4); pre.Bs = zeros(2,20,E,4); pre.Gm = zeros(2,20,E,4); pre.w = zeros(E,4);
pre.cB = zeros(6,20,E); pre.cG = zeros(E,20,2);
for e = 1:E
    xy = m.X(m.quads(e,:),:);
    for k = 1:5
        [B,Bs,dJ] = plateQuadB(xy,pts(k,1),pts(k,2)); G = zeros(2,20);
        for i = 1:4, G(1,5*(i-1)+3) = B(1,5*(i-1)+1); G(2,5*(i-1)+3) = B(2,5*(i-1)+2); end
        if k <= 4
            pre.B(:,:,e,k) = B; pre.Bs(:,:,e,k) = Bs; pre.w(e,k) = dJ; pre.Gm(:,:,e,k) = G;
        else
            pre.cB(:,:,e) = B; pre.cG(e,:,1) = G(1,:); pre.cG(e,:,2) = G(2,:);
        end
    end
end
end
