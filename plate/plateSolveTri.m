function Res = plateSolveTri(P)
% PLATESOLVETRI  static plate analysis on a free polygon outline with a triangle mesh (roadmap X51), as the GUI uses it.
%   Res = plateSolveTri(P)   P = plate input as built by the GUI plus P.outline (n x 2 polygon, straight edges), P.tri = [h plus]
%   (element size [mm], 1 = MITC3+, 0 = MITC3) and P.cut (circles and rectangles of the cutout table become holes; mesh:
%   plateTriOutlineMesh; the points of P.pts are nodes).
%   Constraints follow plateSolveQ: a segment acts on the mesh nodes on it, an inclined segment may carry tang (edge frame).
%   The result is the plateSolveQ result with the fields the GUI reads from the other mesh paths (nx = number of elements, ny = 1,
%   springF, hole = [], tri = true, quality). Large deflection is refused (plateSolveQ).
% Module: plate (public)  |  used by: <GUI>, validation
refuseSecantQ(P);
if ~isfield(P,'outline'), error('plateSolveTri:outline','Give the outline as at least three vertices [x y].'); end
pts = zeros(0,2); if isfield(P,'pts') && ~isempty(P.pts), pts = P.pts(:,1:2); end
m = plateTriOutlineMesh(P.outline,P.cut,P.tri,pts);
PQ = struct('mesh',m,'ABD',P.ABD,'As',P.As,'cons',P.cons,'press',P.press,'pts',P.pts,'NM',P.NM,'lines',P.lines,'ipatch',P.ipatch,'stab',P.stab);
if isfield(P,'nlin'), PQ.nlin = P.nlin; end
Res = plateSolveQ(PQ);
Res.sumReact = Res.sumReact(1:3); Res.nx = m.E; Res.ny = 1; Res.springF = [0 0]; Res.hole = []; Res.tri = true;
Res.quality = struct('minAngle',m.minAngle,'maxAngle',m.maxAngle,'minJ',m.minJ);
end
