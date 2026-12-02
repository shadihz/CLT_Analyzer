function dc = plateSyncEdges(p)
% PLATESYNCEDGES  edge constraint rows follow the plate edges: coordinates, and the DOF flags in the edge frame unless the row is
% Custom (old GUI syncEdgeConstraints).
% Module: gui (private)  |  used by: plateSync
T = plateTypes(); dc = p.constraints;
for r = 1:size(dc,1)
    ri = find(strcmp(T.cregions,dc{r,3}),1);
    if isempty(ri) || ri > 4, continue; end
    dc(r,4:7) = num2cell(plateEdgeXY(p,ri));
    if ~strcmp(dc{r,2},T.ctypes{end}), dc(r,8:12) = num2cell(logical(typeFlags(dc{r,2},plateOrient(p,plateEdgeXY(p,ri))))); end
end
end
