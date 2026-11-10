function [P,C] = triLoop(V,hmax,off)
% Module: plate (private)  |  used by: plateTriMesh
% boundary points of one closed polygon V (n x 2): every edge split into ceil(length / hmax) equal parts (vertices kept); C = the
% constraint edges (node numbers offset by off)
n = size(V,1); P = zeros(0,2);
for i = 1:n
    a = V(i,:); b = V(mod(i,n) + 1,:); k = max(1,ceil(norm(b - a)/hmax - 1e-9));
    P = [P; a + (0:k-1)'/k.*(b - a)]; %#ok<AGROW>
end
np = size(P,1); C = off + [(1:np)' [2:np 1]'];
end
