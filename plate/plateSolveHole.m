function Res = plateSolveHole(P)
% PLATESOLVEHOLE  static plate analysis on a mapped mesh that follows one circular hole (roadmap B3) or one V-notch (B7) exactly.
%   Res = plateSolveHole(P)   P = plate input as built by the GUI: a, b, ABD, As, cons, press, pts, NM, stab, cut (exactly one row: circle
%   [2 xc yc r 0] or V-notch [3 xroot yroot alpha rho edge], rho > 0, edge optional as in plateNotchOutline) and P.map = [n1 n2 nr grade] (circle: elements along each x-side sector, along each
%   y-side sector; V-notch: elements per flank, around the root; then radial layers, radial grading 0 = uniform, > 0 clusters layers at the hole or root). The result is the plateSolveQ result with the extra fields that the GUI
%   reads from a plateSolve result (nx = number of elements, ny = 1, springF, warn, hole = [xc yc r], quality).
%   Large deflection (P.nlin.on) is supported. Not supported on this mesh yet: modal / buckling analysis, rectangular cutouts.
% Module: plate (public)  |  used by: <GUI>, validation
refuseSecantQ(P);                                 % nonlinear in-plane shear (E9) is not on this mesh yet
holeModeCheck(P); holeCutCheck(P);
c = P.cut(1,:); cx = c(2); cy = c(3); r = c(4); isNotch = c(1) == 3;
m = meshOrder(holeMesh(P,c),P);
PQ = struct('mesh',m,'ABD',P.ABD,'As',P.As,'cons',P.cons,'press',P.press,'pts',P.pts,'NM',P.NM,'lines',P.lines,'ipatch',P.ipatch,'stab',P.stab);
if isfield(P,'nlin'), PQ.nlin = P.nlin; end                  % large deflection (von Karman) when P.nlin.on
Res = plateSolveQ(PQ);
Res.sumReact = Res.sumReact(1:3);                         % force reactions only, like plateSolve (the moment sums stay in Res.react)
Res.nx = m.E; Res.ny = 1; Res.springF = [0 0]; Res.hole = [cx cy r]; if isNotch, Res.hole = []; Res.notch = c(2:5); end
Res.quality = struct('minAngle',m.minAngle,'maxAngle',m.maxAngle,'minJ',m.minJ);
end
