function [Bmb,Bs] = plateB(xi,et,hx,hy)
% Module: plate (private)  |  used by: plateElemStiff, plateRecover, plateSolve
% Bmb: [membrane; bending] strain-displacement (6x20); Bs: MITC4 assumed shear (2x20)
[~,Nx,Ny] = shp(xi,et,hx,hy);
Bmb = zeros(6,20);
for i = 1:4
    c = 5*(i-1);
    Bmb(1,c+1) = Nx(i); Bmb(2,c+2) = Ny(i); Bmb(3,c+1) = Ny(i); Bmb(3,c+2) = Nx(i);
    Bmb(4,c+4) = Nx(i); Bmb(5,c+5) = Ny(i); Bmb(6,c+4) = Ny(i); Bmb(6,c+5) = Nx(i);
end
Ba = shearFull(0,-1,hx,hy); Bc = shearFull(0,1,hx,hy);
Bd = shearFull(-1,0,hx,hy); Bb = shearFull(1,0,hx,hy);
Bs = [0.5*(1-et)*Ba(1,:) + 0.5*(1+et)*Bc(1,:); ...
      0.5*(1-xi)*Bd(2,:) + 0.5*(1+xi)*Bb(2,:)];
end
