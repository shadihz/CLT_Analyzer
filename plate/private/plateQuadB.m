function [B,Bs,dJ] = plateQuadB(xy,xi,et)
% Module: plate (private)  |  used by: plateQuadAssemble
% strain-displacement matrices of the general quadrilateral Mindlin element (isoparametric, MITC4 transverse shear) at the natural point
% (xi,et); xy = 4 x 2 node coordinates. B (6 x 20): [eps0; kappa] with kappa = [bx,x; by,y; bx,y + by,x]; Bs (2 x 20): [w,x + bx; w,y + by]
% with the assumed (tied) covariant shear strains of Bathe and Dvorkin; dJ = determinant of the Jacobian.
[~,Nxi,Net] = plateQuadShape(xi,et);
J = [Nxi*xy(:,1), Nxi*xy(:,2); Net*xy(:,1), Net*xy(:,2)]; dJ = det(J); Ji = inv(J);
Nx = Ji(1,1)*Nxi + Ji(1,2)*Net; Ny = Ji(2,1)*Nxi + Ji(2,2)*Net;
B = zeros(6,20);
for i = 1:4
    c = 5*(i-1);
    B(1,c+1) = Nx(i); B(2,c+2) = Ny(i); B(3,c+1) = Ny(i); B(3,c+2) = Nx(i);
    B(4,c+4) = Nx(i); B(5,c+5) = Ny(i); B(6,c+4) = Ny(i); B(6,c+5) = Nx(i);
end
gxi = 0.5*(1-et)*plateQuadCov(xy,0,-1,1) + 0.5*(1+et)*plateQuadCov(xy,0,1,1);
get = 0.5*(1-xi)*plateQuadCov(xy,-1,0,2) + 0.5*(1+xi)*plateQuadCov(xy,1,0,2);
Bs = Ji*[gxi; get];   %#ok<MINV> Ji = inv(J) also maps the bending gradients above
end
