function [N,Nx,Ny] = shp(xi,et,hx,hy)
% Module: plate (private)  |  used by: plateB, plateElemMass, plateGeomUnit, plateSolve, shearFull
% bilinear shape functions of a rectangular element hx x hy and their x, y derivatives (natural derivatives / element size)
[N,Nx,Ny] = plateQuadShape(xi,et); Nx = Nx/hx; Ny = Ny/hy;
end
