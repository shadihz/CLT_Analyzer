function [iex,iey,xiL,etL,onMat] = plateLocateActive(mesh,active,nx,a,b,x,y,tol)
% PLATELOCATEACTIVE  element holding a point, preferring one with material: a point on a line between elements belongs to all of them, so a point on the rim of a cutout must find the element that exists.
%   Outputs as plateLocate; onMat = false when no element at the point has material.
% Module: plate (private)  |  used by: plateSolve
for off = [0 0; -1 -1; 1 -1; -1 1; 1 1]'
    [iex,iey,xiL,etL] = plateLocate(mesh,min(max(x + off(1)*tol,0),a),min(max(y + off(2)*tol,0),b));
    onMat = active(iex + (iey - 1)*nx);
    if onMat, return; end
end
end
