function libHyg(fig,lib,prop)
% LIBHYG  an edited k3 / D3 / Mm field of the selected project material into m.matHyg (a row per material name), then analyse.
% Module: gui (private)  |  used by: libHygFields
m = getappdata(fig,'model'); nm = get(findall(lib,'Tag','libList'),'Value');
if ~strcmp(getappdata(lib,'scope'),'project') || ~any(strcmp(m.mats(:,1),nm)), return; end
k = find(strcmp(m.matHyg.name,nm),1);
if isempty(k), m.matHyg(end+1,:) = {nm,0,0,0}; k = height(m.matHyg); end
m.matHyg.(prop)(k) = get(findall(lib,'Tag',['libH_' prop]),'Value'); setappdata(fig,'model',m);
refreshLaminate(fig);
end
