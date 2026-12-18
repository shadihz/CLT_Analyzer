function [F,snap] = quadPointLoads(F,pts,m)
% Module: plate (private)  |  used by: plateQuadAssemble
% point loads [x y Fx Fy Fz Mbx Mby] snapped to the nearest node (snap = distance [mm]); a point not on the material (in a hole or
% notch, or outside) is refused
snap = zeros(0,1);
for r = 1:size(pts,1)
    [n,snap(end+1,1)] = quadPointNode(m,pts(r,1),pts(r,2),'plateQuadAssemble:pointLoad',r,'Point load'); %#ok<AGROW>
    F(5*(n-1) + (1:5)) = F(5*(n-1) + (1:5)) + pts(r,3:7)';
end
end
