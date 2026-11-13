function [ax,ay,why] = edgeAttract(c)
% Module: plate (private)  |  used by: consAttract
% a fixed or clamped edge (both rotations or both in-plane displacements held): along x = const or y = const the line itself, an
% inclined one the x and y ranges it covers (X66)
ax = zeros(0,2); ay = zeros(0,2); why = {};
if ~((c.dof(4) && c.dof(5)) || (c.dof(1) && c.dof(2))), return; end
if c.x1 == c.x2, ax = [c.x1 c.x1]; why = {sprintf('fixed or clamped edge x = %g',c.x1)};
elseif c.y1 == c.y2, ay = [c.y1 c.y1]; why = {sprintf('fixed or clamped edge y = %g',c.y1)};
else, ax = sort([c.x1 c.x2]); ay = sort([c.y1 c.y2]); why = {sprintf('fixed or clamped inclined edge (%g, %g)-(%g, %g)',c.x1,c.y1,c.x2,c.y2)}; end
end
