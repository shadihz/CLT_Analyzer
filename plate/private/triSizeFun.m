function [f,hmin,hmx] = triSizeFun(hf,hmax)
% Module: plate (private)  |  used by: plateTriMesh, plateTriOutlineMesh
% element size function of a size field hf (k x 3 rows [x y h]): linear interpolation, nearest value outside the points, capped at
% hmax; fewer than three points = their smallest size everywhere; empty = hmax everywhere. hmin / hmx = smallest / largest size
f = @(X) hmax + 0*X(:,1); hmin = hmax; hmx = hmax;
if isempty(hf), return; end
if size(hf,2) ~= 3 || any(~(hf(:,3) > 0)), error('plateTriMesh:field','The size field needs rows [x y h] with h > 0.'); end
hmin = min(hmax,min(hf(:,3))); hmx = min(hmax,max(hf(:,3)));
if size(hf,1) < 3, f = @(X) hmin + 0*X(:,1); hmx = hmin; return; end
F = scatteredInterpolant(hf(:,1),hf(:,2),hf(:,3),'linear','nearest'); f = @(X) min(hmax,F(X(:,1),X(:,2)));
end
