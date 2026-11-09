function [xs,ys,why] = plateMeshAdvice(P,ratio)
% PLATEMESHADVICE  node lines graded toward the places where the stresses change fast (roadmap B6 level 1, scenario rules).
%   [xs,ys,why] = plateMeshAdvice(P,ratio)
%   P      plateSolve input: a, b, nx, ny and the optional cut, pts, cons
%   ratio  largest / smallest element along a graded direction (default 4)
%   xs, ys node lines (1 x nx+1, 1 x ny+1) for P.xs, P.ys. Small elements across circular holes, at rectangular cutout edges,
%          V-notch roots, point loads, point supports and fixed or clamped edges (both rotations or both in-plane displacements
%          held); the size grows linearly with the distance and reaches ratio x the smallest one a quarter plate length away.
%          A direction with nothing to grade toward stays uniform. The element counts nx, ny are kept.
%   why    cell array: the features graded toward (report text)
% Simply supported edges and distributed loads are not graded toward: their stresses vary smoothly.
% Module: plate (public)  |  used by: <GUI>
% Steps (plate/private): meshAttractCut, meshAttractPts (consAttract, edgeAttract), meshGrade per direction.
if nargin < 2, ratio = 4; end
[axC,ayC,whyC] = meshAttractCut(P); [axP,ayP,whyP] = meshAttractPts(P);
ax = [axC; axP]; ay = [ayC; ayP]; why = [whyC whyP];      % attractor intervals [from to]; a point is [x x]
xs = meshGrade(ax,P.a,P.nx,ratio); ys = meshGrade(ay,P.b,P.ny,ratio);
end
