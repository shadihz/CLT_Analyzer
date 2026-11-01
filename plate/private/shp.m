function [N,Nx,Ny] = shp(xi,et,hx,hy)
% Module: plate (private)  |  used by: plateB, plateElemMass, plateGeomUnit, plateSolve, shearFull
xn = [-1 1 1 -1]; en = [-1 -1 1 1];
N  = 0.25*(1+xn*xi).*(1+en*et);
Nx = 0.25*xn.*(1+en*et)/hx;
Ny = 0.25*en.*(1+xn*xi)/hy;
end
