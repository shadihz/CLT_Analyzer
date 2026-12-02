function xy = plateEdgeXY(p,ri)
% PLATEEDGEXY  end points [x1 y1 x2 y2] of plate edge ri (1 left, 2 right, 3 bottom, 4 top); the four-sided plate uses its corners
% (old GUI edgeXY).
% Module: gui (private)  |  used by: platePreset, plateSyncEdges, plateEditC
E = [0 0 0 p.b; p.a 0 p.a p.b; 0 0 p.a 0; 0 p.b p.a p.b];
if p.quad(1), C = plateCorners(p); E = [C(1,:) C(4,:); C(2,:) C(3,:); C(1,:) C(2,:); C(4,:) C(3,:)]; end
xy = E(ri,:);
end
