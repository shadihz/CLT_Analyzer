function Res = plateSolveSkew(P)
% PLATESOLVESKEW  static plate analysis on a four-sided plate with straight edges (parallelogram, trapezoid, rotated rectangle), roadmap B2.
%   Res = plateSolveSkew(P)  P = plate input as built by the GUI plus P.corners (4 x 2, counter-clockwise from bottom-left) and
%   P.map = [nx ny] elements along the bottom/top and left/right edges, uniform spacing, or P.st = {s, t} graded parameter lines
%   (fractions 0..1, roadmap X7: set by plateMeshAdaptQ).
%   Constraints follow plateSolveQ: on an inclined edge give tang = edge tangent and local flags [u_t u_n w b_t b_n].
%   Edge line loads act on the sides between the corners (see plateQuadAssemble). Not supported: cutouts, modal / buckling analysis. Large deflection only without inclined supports.
% Module: plate (public)  |  used by: <GUI>, validation
refuseSecantQ(P);                                 % nonlinear in-plane shear (E9) is not on this mesh yet
if isfield(P,'theory') && strcmpi(P.theory,'rzt'), error('plateSolve:theory','The refined zigzag theory (RZT) works on the rectangular grid mesh only, not on the exact hole / notch mesh or the four-sided plate: switch the exact mesh off or choose first-order shear (FSDT).'); end
if isfield(P,'cut') && ~isempty(P.cut), error('plateSolveSkew:cut','Cutouts are not available on the quadrilateral plate yet.'); end
mp = round(P.map(:)');
st = {linspace(0,1,mp(1)+1),linspace(0,1,mp(2)+1)}; if isfield(P,'st') && ~isempty(P.st), st = P.st; end   % graded lines of plateMeshAdaptQ (X7)
m = meshOrder(plateSkewMesh(P.corners,st{1},st{2}),P);
PQ = struct('mesh',m,'ABD',P.ABD,'As',P.As,'cons',P.cons,'press',P.press,'pts',P.pts,'NM',P.NM,'lines',P.lines,'ipatch',P.ipatch,'stab',P.stab,'corners',P.corners);
Res = quadRun(PQ,P);
end
