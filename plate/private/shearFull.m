function Bs = shearFull(xi,et,hx,hy)
% Module: plate (private)  |  used by: plateB
[N,Nx,Ny] = shp(xi,et,hx,hy); Bs = zeros(2,20);
for i = 1:4
    c = 5*(i-1);
    Bs(1,c+3) = Nx(i); Bs(1,c+4) = N(i);
    Bs(2,c+3) = Ny(i); Bs(2,c+5) = N(i);
end
end
