function [Gxx,Gyy,Gxy] = plateGeomUnit(dx,dy)
% Module: plate (private)  |  used by: plateSolve
% unit geometric-stiffness blocks:  Kg_e = Nx0*Gxx + Ny0*Gyy + Nxy0*Gxy
hx = dx/2; hy = dy/2; g = 1/sqrt(3);
Gxx = zeros(20); Gyy = zeros(20); Gxy = zeros(20);
for xi = [-g g]
    for et = [-g g]
        [~,Nx,Ny] = shp(xi,et,hx,hy);
        G1 = zeros(1,20); G2 = zeros(1,20);
        for i = 1:4, G1(5*(i-1)+3) = Nx(i); G2(5*(i-1)+3) = Ny(i); end
        Gxx = Gxx + (G1'*G1)*hx*hy; Gyy = Gyy + (G2'*G2)*hx*hy;
        Gxy = Gxy + (G1'*G2 + G2'*G1)*hx*hy;
    end
end
end
