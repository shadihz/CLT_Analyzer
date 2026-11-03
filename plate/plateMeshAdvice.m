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
if nargin < 2, ratio = 4; end
ax = zeros(0,2); ay = zeros(0,2); why = {};             % attractor intervals [from to]; a point is [x x]
if isfield(P,'cut')
    for r = 1:size(P.cut,1)
        c = P.cut(r,:);
        if c(1) == 1
            ax = [ax; c([2 2]); c([4 4])]; ay = [ay; c([3 3]); c([5 5])]; why{end+1} = sprintf('rectangular cutout %g..%g x %g..%g',c(2),c(4),c(3),c(5)); %#ok<AGROW>
        elseif c(1) == 2
            ax(end+1,:) = c(2) + [-1 1]*c(4); ay(end+1,:) = c(3) + [-1 1]*c(4); why{end+1} = sprintf('circular hole at (%g, %g)',c(2),c(3)); %#ok<AGROW>
        else
            ax(end+1,:) = c([2 2]); ay(end+1,:) = c([3 3]); why{end+1} = sprintf('V-notch root at (%g, %g)',c(2),c(3)); %#ok<AGROW>
        end
    end
end
if isfield(P,'pts')
    for r = find(any(abs(P.pts(:,3:7)) > 0,2))'
        ax(end+1,:) = P.pts(r,[1 1]); ay(end+1,:) = P.pts(r,[2 2]); why{end+1} = sprintf('point load at (%g, %g)',P.pts(r,1),P.pts(r,2)); %#ok<AGROW>
    end
end
if isfield(P,'cons')
    for r = 1:numel(P.cons)
        c = P.cons(r); pt = c.x1 == c.x2 && c.y1 == c.y2;
        if pt && c.dof(3)
            ax(end+1,:) = [c.x1 c.x1]; ay(end+1,:) = [c.y1 c.y1]; why{end+1} = sprintf('point support at (%g, %g)',c.x1,c.y1); %#ok<AGROW>
        elseif ~pt && ((c.dof(4) && c.dof(5)) || (c.dof(1) && c.dof(2)))
            if c.x1 == c.x2, ax(end+1,:) = [c.x1 c.x1]; why{end+1} = sprintf('fixed or clamped edge x = %g',c.x1); %#ok<AGROW>
            elseif c.y1 == c.y2, ay(end+1,:) = [c.y1 c.y1]; why{end+1} = sprintf('fixed or clamped edge y = %g',c.y1); end %#ok<AGROW>
        end
    end
end
out = {[],[]}; att = {ax,ay}; Ls = [P.a P.b]; ns = [P.nx P.ny];
for k = 1:2
    if isempty(att{k}), out{k} = linspace(0,Ls(k),ns(k) + 1); continue; end
    x = linspace(0,Ls(k),4001); xm = (x(1:end-1) + x(2:end))/2;
    d = min(max(att{k}(:,1) - xm,0) + max(xm - att{k}(:,2),0),[],1);          % distance to the nearest interval
    out{k} = equiLines(x,1./min(1 + (ratio - 1)*d/(0.25*Ls(k)),ratio),ns(k));
end
[xs,ys] = out{:};
end
