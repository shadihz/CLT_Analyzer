function plateView(fig)
% PLATEVIEW  Analysis > Plate from the model: controls, tables, preview, mesh summary (with the old GUI's enable rules), and
% Results > Plate.
% Module: gui (private)  |  used by: guiPlate, plateChanged
m = getappdata(fig,'model'); p = m.plate; tg = @(t) findall(fig,'Tag',t);
modelView(fig);
T = plateTables(); for k = 1:size(T,1), set(tg(T{k,1}),'Data',p.(T{k,2})); end
[t,warn] = plateMeshText(p); set(tg('v3PlMeshInfo'),'Text',t,'FontColor',ternary(warn,[0.75 0.3 0],[0.25 0.25 0.25]));
grid = ~p.quad(1) && ~p.map(1) && ~p.tri(1); on = @(b) ternary(b,'on','off');
set(tg('v3PlTarget'),'Enable',on(strcmp(p.mesh,'error'))); set([tg('v3PlGx') tg('v3PlGy')],'Enable',on(~(~strcmp(p.mesh,'manual') && grid)));
set([tg('v3PlA') tg('v3PlB')],'Enable',on(~(p.quad(1) || p.tri(1))));          % an outline sets a, b (its bounding box)
platePreview(fig);
plateResultsView(fig);
end
