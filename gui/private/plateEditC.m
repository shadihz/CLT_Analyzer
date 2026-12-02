function dc = plateEditC(p,r,c)
% PLATEEDITC  constraint row r after an edit of column c: a region sets the edge coordinates, coordinates set the region, type or
% geometry set the DOF flags, a flag edit makes the row Custom (old GUI onEditC).
% Module: gui (private)  |  used by: plateTableEdit
T = plateTypes(); dc = p.constraints;
if c == 3
    ri = find(strcmp(T.cregions,dc{r,3}),1); if ri <= 4, dc(r,4:7) = num2cell(plateEdgeXY(p,ri)); end
end
if c >= 4 && c <= 7, dc{r,3} = T.cregions{plateMatchEdge(p,cell2mat(dc(r,4:7)))}; end
if any(c == 2:7) && ~strcmp(dc{r,2},T.ctypes{end})
    dc(r,8:12) = num2cell(logical(typeFlags(dc{r,2},plateOrient(p,cell2mat(dc(r,4:7))))));
end
if c >= 8 && c <= 12, dc{r,2} = T.ctypes{end}; end
end
