function [ax,ay,why] = consAttract(c)
% Module: plate (private)  |  used by: meshAttractPts
% grading attractors of one constraint: a point support that holds w, or a fixed or clamped straight edge (edgeAttract)
ax = zeros(0,2); ay = zeros(0,2); why = {};
pt = c.x1 == c.x2 && c.y1 == c.y2;
if pt && c.dof(3)
    ax = [c.x1 c.x1]; ay = [c.y1 c.y1]; why = {sprintf('point support at (%g, %g)',c.x1,c.y1)};
elseif ~pt
    [ax,ay,why] = edgeAttract(c);
end
end
