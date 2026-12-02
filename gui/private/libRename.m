function libRename(fig,lib)
% LIBRENAME  rename the selected project material (names unique and non-empty); its layers follow (old GUI onEditM).
% Module: gui (private)  |  used by: libFormPanel
m = getappdata(fig,'model'); old = get(findall(lib,'Tag','libList'),'Value'); new = strtrim(get(findall(lib,'Tag','libName'),'Value'));
k = find(strcmp(m.mats(:,1),old),1);
if isempty(k) || strcmp(new,old), return; end
if isempty(new) || any(strcmp(m.mats(:,1),new))
    set(findall(lib,'Tag','libName'),'Value',old); error('Material names must be unique and non-empty.');
end
m.mats{k,1} = new; m.layers(strcmp(m.layers(:,1),old),1) = {new}; m.matStats.material(strcmp(m.matStats.material,old)) = {new}; m.matHyg.name(strcmp(m.matHyg.name,old)) = {new};
setappdata(fig,'model',m); libList(fig,lib,new);
refreshLaminate(fig);
end
