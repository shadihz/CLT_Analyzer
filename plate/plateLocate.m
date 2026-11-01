function [iex,iey,xi,et] = plateLocate(m,x,y)
% PLATELOCATE  element that contains the point (x,y) and the local coordinates (-1..1) of the point inside it (roadmap B0).
%   m = plateMesh(P). A point on a node line belongs to the element on its right / above (the last element at the plate edge).
% Module: plate (public)  |  used by: plateSolve
iex = min(max(find(m.xs <= x,1,'last'),1),m.nx);
iey = min(max(find(m.ys <= y,1,'last'),1),m.ny);
xi = 2*(x - m.xs(iex))/m.dxv(iex) - 1;
et = 2*(y - m.ys(iey))/m.dyv(iey) - 1;
end
