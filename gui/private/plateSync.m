function p = plateSync(p,tag)
% PLATESYNC  keep the plate inputs consistent after an edit of control tag (old GUI onTriToggle, onGeoChange, syncEdgeConstraints):
% the free outline excludes the four-sided plate and the exact mesh; a, b follow an outline (plateOutlineAB); edge constraints
% follow the plate edges and their orientation.
% Module: gui (private)  |  used by: plateChanged
if strcmp(tag,'v3PlTri') && p.tri(1), p.quad(1) = 0; p.map(1) = 0; end
if p.quad(1) || p.map(1), p.tri(1) = 0; end
p = plateOutlineAB(p);
p.constraints = plateSyncEdges(p);
end
