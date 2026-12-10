function cut = plateCuts(p)
% PLATECUTS  the switched-on cutout rows as plate-input rows: [1 x1 y1 x2 y2 0] rectangle, [2 xc yc r 0 0] circle,
% [3 xroot yroot angle rho edge] V-notch (old GUI readGeometry); a notch on an outline edge needs the free outline (X95).
% Module: gui (private)  |  used by: plateGeometry
T = plateTypes(); cut = zeros(0,6); dcu = p.cutouts;
for r = 1:size(dcu,1)
    if ~dcu{r,1}, continue; end
    v = cell2mat(dcu(r,3:6));
    if strcmp(dcu{r,2},T.cutShapes{1}), cut(end+1,:) = [1 v 0]; %#ok<AGROW>
    elseif startsWith(dcu{r,2},'V-notch'), cut(end+1,:) = [3 v notchEdge(dcu{r,2})]; %#ok<AGROW>
        if cut(end,6) < 0 && ~p.tri(1)   % roadmap X95
            error('plateInput:outlineNotch','Cutout row %d (%s) needs the free outline: switch the free outline on (Shape & mesh), or choose an edge notch (V-notch left / right / bottom / top).',r,dcu{r,2});
        end
    else, cut(end+1,:) = [2 v(1) v(2) v(3) 0 0]; %#ok<AGROW>
    end
end
end
