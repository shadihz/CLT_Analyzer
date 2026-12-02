function C = plateCorners(p)
% PLATECORNERS  corners of the four-sided outline [x y] (corner 1 at the origin, counter-clockwise; old GUI quadCorners).
% Module: gui (private)  |  used by: plateEdgeXY, plateGeometry, platePreview
C = [0 0; p.quad(2) p.quad(3); p.quad(4) p.quad(5); p.quad(6) p.quad(7)];
end
