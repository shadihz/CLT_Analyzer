function dc = platePreset(p,k)
% PLATEPRESET  constraint table of support preset k (plateTypes().presets; old GUI applyPreset).
% Module: gui (private)  |  used by: plateDefault, plateAction
T = plateTypes(); dc = cell(0,12);
eds = {[1 1; 1 2; 1 3; 1 4],[3 1; 3 2; 3 3; 3 4],[4 1],[1 1; 1 2],[3 1; 1 2]};     % presets 1-5: rows [constraint type, edge]
if k == 6
    for x = [0 p.a], for y = [0 p.b], dc(end+1,:) = plateCRow(p,T.ctypes{2},T.cregions{5},[x y x y],'p'); end, end %#ok<AGROW>
elseif k >= 1 && k <= 5
    for j = 1:size(eds{k},1)
        ri = eds{k}(j,2); dc(end+1,:) = plateCRow(p,T.ctypes{eds{k}(j,1)},T.cregions{ri},plateEdgeXY(p,ri),''); %#ok<AGROW>
    end
end
end
