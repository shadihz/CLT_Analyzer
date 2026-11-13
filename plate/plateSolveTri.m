function Res = plateSolveTri(P)
% PLATESOLVETRI  static plate analysis on a free polygon outline with a triangle mesh (roadmap X51), as the GUI uses it.
%   Res = plateSolveTri(P)   P = plate input as built by the GUI plus P.outline (n x 2 polygon, straight edges), P.tri = [h plus]
%   (element size [mm], 1 = MITC3+, 0 = MITC3) and P.cut (circles and rectangles of the cutout table become holes; mesh:
%   plateTriOutlineMesh; the points of P.pts are nodes).
%   Constraints follow plateSolveQ: a segment acts on the mesh nodes on it, an inclined segment may carry tang (edge frame).
%   The result is the plateSolveQ result with the fields the GUI reads from the other mesh paths (nx = number of elements, ny = 1,
%   springF, hole = [], tri = true, quality). Large deflection runs with P.nlin (centroid von Karman terms, X63).
% Module: plate (public)  |  used by: <GUI>, validation
refuseSecantQ(P);
if ~isfield(P,'outline'), error('plateSolveTri:outline','Give the outline as at least three vertices [x y].'); end
pts = zeros(0,2); if isfield(P,'pts') && ~isempty(P.pts), pts = P.pts(:,1:2); end
c = P.cons; c = c([c.x1] == [c.x2] & [c.y1] == [c.y2]); pts = [pts; [c.x1]' [c.y1]'];   % point constraints are nodes (X61: every adapted round)
hf = zeros(0,3); if isfield(P,'triField'), hf = P.triField; end         % size field of plateMeshAdaptQ (roadmap X53)
m = plateTriOutlineMesh(P.outline,P.cut,P.tri,pts,hf);
PQ = struct('mesh',m,'ABD',P.ABD,'As',P.As,'cons',P.cons,'press',P.press,'pts',P.pts,'NM',P.NM,'lines',P.lines,'ipatch',P.ipatch,'stab',P.stab);
Res = quadRun(PQ,P); Res.tri = true;
end
