function m = plateTriMesh(outline,holes,hmax,pts,hf)
% PLATETRIMESH  triangle mesh of a polygon outline with polygon holes (roadmap B4), for the 3-node MITC3 element of plateSolveQ.
%   m = plateTriMesh(outline,holes,hmax,pts,hf)  outline n x 2 polygon [mm], holes cell array of polygons (no overlap, inside the outline),
%   hmax target element size, pts optional k x 2 points that must be nodes (point loads, probes, centre). Polygon edges longer than hmax
%   are split; the vertices stay nodes (a circle given by vertices spaced <= hmax keeps all its nodes on the circle). Interior nodes: a
%   triangular lattice, smoothed; triangles from a constrained Delaunay triangulation (base MATLAB).
%   hf optional size field (roadmap X53): rows [x y h], element size h interpolated linearly between the points (nearest value
%   outside), capped at hmax; edges are split by the local size, the interior lattice is built per size level. Empty = uniform hmax.
%   m.X, m.elems (E x 3, counter-clockwise), m.type = 'tri3', m.quads = [elems elems(:,3)] (degenerate quadrilaterals for the plots,
%   gradients and edge searches of the quadrilateral code), m.edges, m.nn, m.E, m.xc, m.yc, m.area, m.minAngle, m.maxAngle, m.minJ,
%   m.a, m.b as plateQuadMesh. Set m.plus = true for the MITC3+ element (Lee, Lee and Bathe 2014: far better on thin plates).
% Module: plate (public)  |  used by: plateTriOutlineMesh, validation
if nargin < 2, holes = {}; end
if nargin < 4, pts = zeros(0,2); end
g = {}; if nargin > 4 && ~isempty(hf), [hfun,hmin,hmx] = triSizeFun(hf,hmax); g = {hfun}; end
loops = [{outline} holes(:)']; P = zeros(0,2); Cn = zeros(0,2);
for k = 1:numel(loops), [Pk,Ck] = triLoop(loops{k},hmax,size(P,1),g{:}); P = [P; Pk]; Cn = [Cn; Ck]; end %#ok<AGROW>
nb = size(P,1); P = [P; pts];
if isempty(g), Xi = triLattice(loops,P,hmax); else, Xi = triGraded(loops,[P; (P(Cn(:,1),:) + P(Cn(:,2),:))/2],hfun,hmin,hmx); end   % edge midpoints: boundary spacing may reach sqrt(2) lattice spacings
[X,T] = triSmooth(P,Xi,Cn,nb + size(pts,1));
m = triMeshData(X,T);
end
