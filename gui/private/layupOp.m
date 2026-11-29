function layupOp(fig,op)
% LAYUPOP  a layup button (add, delete, up, down, mirror) on the selected rows; the selection follows a moved row.
% Module: gui (private)  |  used by: guiStepLayup
m = getappdata(fig,'model');
[m.layers,sel] = layupEdit(m.layers,op,getappdata(fig,'selL'),m.mats{1,1});
setappdata(fig,'model',m); setappdata(fig,'selL',sel);
refreshLaminate(fig);
if isscalar(sel), try, set(findall(fig,'Tag','v3Layers'),'Selection',[sel 1]); catch, end, end %#ok<NOCOMMA>
end
