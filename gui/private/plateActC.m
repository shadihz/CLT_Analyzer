function dc = plateActC(p,act,k,sel)
% PLATEACTC  constraint table after a supports button: preset k, clear, add edge (left, simply supported), add point (centre,
% w only), duplicate or delete the selected rows (old GUI applyPreset, clearC, addEdgeC, addPointC, dupC, delRows).
% Module: gui (private)  |  used by: plateAction
T = plateTypes(); dc = p.constraints;
switch act
    case 'preset',    dc = platePreset(p,k);
    case 'clearC',    dc = cell(0,12);
    case 'addEdge',   dc(end+1,:) = plateCRow(p,T.ctypes{1},T.cregions{1},plateEdgeXY(p,1),'');
    case 'addPointC', dc(end+1,:) = plateCRow(p,T.ctypes{2},T.cregions{5},[p.a/2 p.b/2 p.a/2 p.b/2],'p');
    case 'dupC'
        if isempty(sel), error('Select constraint row(s) first.'); end
        dc = [dc; dc(sel,:)];
    otherwise
        if isempty(sel), error('Select constraint row(s) first.'); end
        dc(sel,:) = [];
end
end
