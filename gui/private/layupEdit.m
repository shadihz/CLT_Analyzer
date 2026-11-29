function [dl,sel] = layupEdit(dl,op,sel,mat1)
% LAYUPEDIT  layer table dl (material / angle / t) after a layup operation on the selected rows sel (old GUI addLayer,
% delRows, moveLayer, mirrorLayers). mat1: material of the first layer of an empty table.
% Module: gui (private)  |  used by: layupOp
switch op
    case 'add'
        if isempty(dl), dl = {mat1,0,0.125}; return; end
        pos = size(dl,1); if ~isempty(sel), pos = max(sel); end
        dl = [dl(1:pos,:); {dl{pos,1},0,dl{pos,3}}; dl(pos+1:end,:)];
    case 'delete'
        if isempty(sel), error('Select a layer row first.'); end
        dl(sel,:) = []; sel = [];
    case {'up','down'}
        [dl,sel] = layupMove(dl,sel,2*strcmp(op,'down') - 1);
    otherwise
        dl = [dl; flipud(dl)];
end
end
