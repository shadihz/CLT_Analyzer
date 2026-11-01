function m = plateSkewMesh(C,sx,sy)
% PLATESKEWMESH  structured quadrilateral mesh of a plate with four straight edges (parallelogram, trapezoid, any convex or mildly non-convex quadrilateral), roadmap B2.
%   m = plateSkewMesh(C,sx,sy)  C = 4 x 2 corners [x y] counter-clockwise: C1 bottom-left, C2 bottom-right, C3 top-right, C4 top-left
%   (edges: bottom C1-C2, right C2-C3, top C4-C3, left C1-C4). sx, sy = node positions as fractions 0..1 along the bottom/top edge and
%   along the left/right edge (uniform: linspace; graded: any increasing vector from 0 to 1). Bilinear (transfinite) mapping of the unit square.
%   m = plateQuadMesh result plus m.corners, m.nx, m.ny; node (i,j) = i + (j-1)*(nx+1), element (i,j) = i + (j-1)*nx.
%   Errors when an element is inverted (non-convex corner, crossing edges, clockwise corner order).
% Module: plate (public)  |  used by: validation, <GUI>
sx = sx(:)'; sy = sy(:)'; nx = numel(sx) - 1; ny = numel(sy) - 1;
if abs(sx(1)) > 1e-12 || abs(sx(end) - 1) > 1e-12 || abs(sy(1)) > 1e-12 || abs(sy(end) - 1) > 1e-12 || any(diff(sx) <= 0) || any(diff(sy) <= 0)
    error('plateSkewMesh:fractions','sx and sy must increase from 0 to 1.');
end
if ~isequal(size(C),[4 2]), error('plateSkewMesh:corners','C must be 4 x 2.'); end
[S,Tt] = ndgrid(sx,sy);
X = [reshape((1-S).*(1-Tt)*C(1,1) + S.*(1-Tt)*C(2,1) + S.*Tt*C(3,1) + (1-S).*Tt*C(4,1),[],1), ...
     reshape((1-S).*(1-Tt)*C(1,2) + S.*(1-Tt)*C(2,2) + S.*Tt*C(3,2) + (1-S).*Tt*C(4,2),[],1)];
id = reshape(1:(nx+1)*(ny+1),nx+1,ny+1); quads = zeros(nx*ny,4);
for j = 1:ny
    for i = 1:nx, quads(i + (j-1)*nx,:) = [id(i,j) id(i+1,j) id(i+1,j+1) id(i,j+1)]; end
end
if (C(2,1)-C(1,1))*(C(3,2)-C(1,2)) - (C(2,2)-C(1,2))*(C(3,1)-C(1,1)) <= 0 && (C(3,1)-C(1,1))*(C(4,2)-C(1,2)) - (C(3,2)-C(1,2))*(C(4,1)-C(1,1)) <= 0
    error('plateSkewMesh:orientation','The corners must be given counter-clockwise: bottom-left, bottom-right, top-right, top-left.');
end
m = plateQuadMesh(X,quads); m.corners = C; m.nx = nx; m.ny = ny;
end
