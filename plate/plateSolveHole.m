function Res = plateSolveHole(P)
% PLATESOLVEHOLE  static plate analysis on a mapped mesh that follows one circular hole (roadmap B3) or one V-notch (B7) exactly.
%   Res = plateSolveHole(P)   P = plate input as built by the GUI: a, b, ABD, As, cons, press, pts, NM, stab, cut (exactly one row: circle
%   [2 xc yc r 0] or V-notch [3 xroot yroot alpha rho edge], rho > 0, edge optional as in plateNotchOutline) and P.map = [n1 n2 nr grade] (circle: elements along each x-side sector, along each
%   y-side sector; V-notch: elements per flank, around the root; then radial layers, radial grading 0 = uniform, > 0 clusters layers at the hole or root). The result is the plateSolveQ result with the extra fields that the GUI
%   reads from a plateSolve result (nx = number of elements, ny = 1, springF, warn, hole = [xc yc r], quality).
%   Large deflection (P.nlin.on) is supported. Not supported on this mesh yet: modal / buckling analysis, rectangular cutouts.
% Module: plate (public)  |  used by: <GUI>, validation
if isfield(P,'analysis') && ~strcmp(P.analysis,'static'), error('plateSolveHole:analysis','The mapped hole mesh supports the static analysis only.'); end
if isfield(P,'theory') && strcmpi(P.theory,'rzt'), error('plateSolve:theory','The refined zigzag theory (RZT) works on the rectangular grid mesh only, not on the exact hole / notch mesh or the four-sided plate: switch the exact mesh off or choose first-order shear (FSDT).'); end
if ~isfield(P,'cut') || size(P.cut,1) ~= 1 || ~ismember(P.cut(1,1),[2 3])
    error('plateSolveHole:cut','The mapped mesh needs exactly one circular hole or one V-notch and no other cutout.');
end
c = P.cut(1,:); cx = c(2); cy = c(3); r = c(4); isNotch = c(1) == 3;
if ~isNotch && (~(r > 0) || min([cx cy P.a - cx P.b - cy]) <= 1.05*r)
    error('plateSolveHole:place','The hole (radius %.3g) must lie inside the plate with a clear margin of at least 5 %% of the radius to every edge.',r);
end
mp = P.map(:)'; if numel(mp) < 4, mp(4) = 0; end
if isNotch, m = plateNotchMesh(P.a,P.b,cx,cy,c(4),c(5),round(mp(1)),round(mp(2)),round(mp(3)),mp(4),c(6:end));   % V-notch: map = [flank root layers grade]
else, m = plateHoleMesh(P.a,P.b,cx,cy,r,round(mp(1)),round(mp(2)),round(mp(3)),mp(4)); end
PQ = struct('mesh',m,'ABD',P.ABD,'As',P.As,'cons',P.cons,'press',P.press,'pts',P.pts,'NM',P.NM,'lines',P.lines,'ipatch',P.ipatch,'stab',P.stab);
if isfield(P,'nlin'), PQ.nlin = P.nlin; end                  % large deflection (von Karman) when P.nlin.on
Res = plateSolveQ(PQ);
Res.sumReact = Res.sumReact(1:3);                         % force reactions only, like plateSolve (the moment sums stay in Res.react)
Res.nx = m.E; Res.ny = 1; Res.springF = [0 0]; Res.hole = [cx cy r]; if isNotch, Res.hole = []; Res.notch = c(2:5); end
Res.quality = struct('minAngle',m.minAngle,'maxAngle',m.maxAngle,'minJ',m.minJ);
end
