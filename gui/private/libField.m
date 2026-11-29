function libField(fig,lib,j)
% LIBFIELD  an edited form field (property j of materialSchema) of the selected project material: into the model, then analyse.
% Module: gui (private)  |  used by: libFormPanel
m = getappdata(fig,'model'); sch = materialSchema();
k = find(strcmp(m.mats(:,1),get(findall(lib,'Tag','libList'),'Value')),1);
if isempty(k) || ~strcmp(getappdata(lib,'scope'),'project'), return; end
m.mats{k,j + 1} = get(findall(lib,'Tag',['libF_' sch(j).prop]),'Value'); setappdata(fig,'model',m);
refreshLaminate(fig);
end
