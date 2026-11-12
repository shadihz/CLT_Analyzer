function [P,ad,Res] = plateMeshAdapt(P,target,opt)
% PLATEMESHADAPT  error-driven grid mesh (roadmap B6 level 2): solve, estimate the error, regrade and refine the node lines, repeat.
%   [P,ad,Res] = plateMeshAdapt(P,target,opt)
%   P       plateSolve input on the rectangular grid; its nx, ny (and xs, ys if set) are the start mesh
%   target  relative error in the energy norm (plateErrorIndicator), e.g. 0.05
%   opt     optional struct: maxEl (element limit, default 40000), maxIter (rounds, default 6), ratio (largest / smallest element, default 10)
%   P       the input with the final nx, ny, xs, ys;  Res  the linear static result on that mesh
%   ad      per round: nx, ny, nel, dof, wmax [mm], W strain energy [N.mm], eta (estimate), time [s];
%           met (logical), msg, target, lines (report text)
% Each round sizes the columns and the rows of elements separately: every column (row) gets the same share of the error
% (bilinear elements, error ~ size), and the element counts grow by the factor the global estimate asks for (1.2 to 2 per
% direction). The rounds are LINEAR STATIC; a large-deflection or eigenvalue analysis afterwards uses the final mesh.
% General meshes: plateMeshAdaptQ (roadmap X7 / X53).
% Module: plate (public)  |  used by: <GUI>
if adaptKind(P) > 0
    error('plateMeshAdapt:mesh','The adaptive mesh works on the rectangular grid only, not on the mapped hole mesh or the four-sided outline.');
end
if nargin < 3, opt = struct(); end
if ~isfield(P,'xs') || isempty(P.xs), P.xs = linspace(0,P.a,P.nx + 1); end
if ~isfield(P,'ys') || isempty(P.ys), P.ys = linspace(0,P.b,P.ny + 1); end
[P,ad,Res] = adaptLoop(P,target,opt,@gridRound,@(P,~,eta,etaG,o) gridStep(P,eta,etaG,target,o));
ad.lines = adaptReport(ad,'recovery estimate', ...
    '  Elements next to point loads, point supports, cutout corners and notch roots are left out of the estimate (singular, accuracy policy item 2).');
end
