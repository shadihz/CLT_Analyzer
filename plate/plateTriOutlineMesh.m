function m = plateTriOutlineMesh(outline,cut,tri,varargin)
% PLATETRIOUTLINEMESH  triangle mesh of a free polygon outline with the holes of the GUI cutout table (roadmap X51).
%   m = plateTriOutlineMesh(outline,cut,tri,pts,hf)   outline n x 2 polygon (n >= 3); cut = cutout rows of the GUI: rectangles
%   [1 x1 y1 x2 y2 0] and circles [2 xc yc r 0 0] become holes (a circle as a polygon with vertices spaced at most h, at least 8, so
%   its nodes lie on the circle), V-notches [3 xroot yroot alpha rho edge] are cut into the outline (plateNotchOutline on the bounding box
%   [0 a] x [0 b]; the notch must open on an edge of the outline; roadmap X59); tri = [h plus] element size [mm] and element (1 = MITC3+, 0 = MITC3);
%   pts = k x 2 points that must be nodes (optional); hf = size field [x y h] of plateTriMesh (optional, roadmap X53: a circle then gets
%   the smallest local size of its rim). m = plateTriMesh result with m.plus set.
% Module: plate (public)  |  used by: plateSolveTri, <GUI>
if size(outline,1) < 3 || size(outline,2) ~= 2, error('plateSolveTri:outline','Give the outline as at least three vertices [x y].'); end
ij = outlineCrossing(outline); if ~isempty(ij), error('plateSolveTri:outline','The outline crosses itself (edges %d and %d): move a vertex or change the order of the vertices.',ij(1),ij(2)); end   % X60
h = tri(1); if ~(h > 0), error('plateSolveTri:size','The element size must be positive.'); end
op = {zeros(0,2),zeros(0,3)}; op(1:numel(varargin)) = varargin; [pts,hf] = op{:};   % optional pts and size field hf
fz = triSizeFun(hf,h); u = 2*pi*(0:15)'/16; hz = @(c) min(fz(c(2:3) + c(4)*[cos(u) sin(u)]));   % smallest size on a circle rim
holes = cell(1,size(cut,1));
for r = 1:size(cut,1)
    c = cut(r,:);
    switch c(1)
        case 1, holes{r} = [c(2) c(3); c(4) c(3); c(4) c(5); c(2) c(5)];
        case 2, nC = max(8,ceil(2*pi*c(4)/hz(c))); t = 2*pi*(0:nC-1)'/nC; holes{r} = c(2:3) + c(4)*[cos(t) sin(t)];
        case 3, outline = notchIntoOutline(outline,c);
        otherwise, error('plateSolveTri:cut','Cutout type %g is not known: 1 rectangle, 2 circle, 3 V-notch.',c(1));
    end
end
m = plateTriMesh(outline,holes(~cellfun(@isempty,holes)),h,pts,hf); m.plus = tri(2) ~= 0;
end
