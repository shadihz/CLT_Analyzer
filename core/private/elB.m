function B = elB(a,b,hy,hz)
% Module: core (private)  |  used by: freeEdge
% strain-displacement matrix (6 x 12) of a rectangular 4-node element at (a,b) in [-1,1]^2; DOF [U V W] per node, strains
% [ex-part 0; V,y; W,z; V,z + W,y; U,z; U,y] (the constant ex is added outside)
an = [-1 1 1 -1]; bn = [-1 -1 1 1]; dNy = an.*(1 + bn*b)/(4*hy); dNz = bn.*(1 + an*a)/(4*hz); B = zeros(6,12);
for i = 1:4
    c = 3*(i - 1); B(2,c+2) = dNy(i); B(3,c+3) = dNz(i); B(4,c+2) = dNz(i); B(4,c+3) = dNy(i); B(5,c+1) = dNz(i); B(6,c+1) = dNy(i);
end
end
