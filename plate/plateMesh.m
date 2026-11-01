function m = plateMesh(P)
% PLATEMESH  structured quadrilateral mesh of the plate: node lines, element sizes, centroids, connectivity (roadmap B0 / B1).
%   m = plateMesh(P) uses P.a, P.b, P.nx, P.ny and the OPTIONAL node lines P.xs (1 x nx+1) and P.ys (1 x ny+1) of a graded mesh.
%   Without P.xs / P.ys the mesh is uniform. The rest of the plate module takes every element size from this struct, never from a/nx.
%   m.xs, m.ys          node lines;  m.dxv (1 x nx), m.dyv (1 x ny) element widths and heights
%   m.ex, m.ey          element grid indices (E x 1, x runs fastest);  m.nodes (E x 4) counter-clockwise from the lower-left corner
%   m.dxE, m.dyE, m.hxE, m.hyE, m.xcE, m.ycE   element sizes, half sizes and centroids (E x 1)
%   m.xcv (nx x 1), m.ycv (ny x 1)             centroid coordinates along each direction
%   m.sizes (nu x 2), m.sizeId (E x 1)         distinct element sizes; element matrices are computed once per distinct size
% Module: plate (public)  |  used by: plateSolve, plateRecover
a = P.a; b = P.b; nx = P.nx; ny = P.ny; tol = 1e-7*max(a,b);
if isfield(P,'xs') && ~isempty(P.xs), xs = P.xs(:)'; else, xs = linspace(0,a,nx+1); end
if isfield(P,'ys') && ~isempty(P.ys), ys = P.ys(:)'; else, ys = linspace(0,b,ny+1); end
if numel(xs) ~= nx+1 || abs(xs(1)) > tol || abs(xs(end)-a) > tol || any(diff(xs) <= 0)
    error('plateMesh:xs','P.xs must be strictly increasing, run from 0 to a and have nx+1 entries.');
end
if numel(ys) ~= ny+1 || abs(ys(1)) > tol || abs(ys(end)-b) > tol || any(diff(ys) <= 0)
    error('plateMesh:ys','P.ys must be strictly increasing, run from 0 to b and have ny+1 entries.');
end
m.a = a; m.b = b; m.nx = nx; m.ny = ny; m.E = nx*ny; m.xs = xs; m.ys = ys; m.dxv = diff(xs); m.dyv = diff(ys);
[ex,ey] = ndgrid(1:nx,1:ny); m.ex = ex(:); m.ey = ey(:);
m.dxE = m.dxv(m.ex)'; m.dyE = m.dyv(m.ey)'; m.hxE = m.dxE/2; m.hyE = m.dyE/2;
m.xcv = ((xs(1:end-1) + xs(2:end))/2)'; m.ycv = ((ys(1:end-1) + ys(2:end))/2)';
m.xcE = m.xcv(m.ex); m.ycE = m.ycv(m.ey);
n1 = m.ex + (m.ey-1)*(nx+1); m.nodes = [n1, n1+1, n1+1+(nx+1), n1+(nx+1)];
key = round([m.dxE m.dyE]/(1e-9*max(a,b)));
[~,ia,ic] = unique(key,'rows'); m.sizes = [m.dxE(ia) m.dyE(ia)]; m.sizeId = ic;
end
