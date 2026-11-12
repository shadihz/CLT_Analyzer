function [P,C] = triLoop(V,hmax,off,hfun)
% Module: plate (private)  |  used by: plateTriMesh
% boundary points of one closed polygon V (n x 2): every edge split into ceil(length / hmax) equal parts (vertices kept); with a size
% function hfun (roadmap X53) into ceil(integral of ds / h) parts of equal integral; C = the constraint edges (node numbers offset by off)
n = size(V,1); P = zeros(0,2); s = linspace(0,1,65)';
for i = 1:n
    a = V(i,:); b = V(mod(i,n) + 1,:);
    if nargin < 4
        k = max(1,ceil(norm(b - a)/hmax - 1e-9)); t = (0:k-1)'/k;
    else
        g = cumtrapz(s,1./hfun(a + s.*(b - a)))*norm(b - a); k = max(1,ceil(g(end) - 1e-9)); t = interp1(g,s,(0:k-1)'/k*g(end));
    end
    P = [P; a + t.*(b - a)]; %#ok<AGROW>
end
np = size(P,1); C = off + [(1:np)' [2:np 1]'];
end
