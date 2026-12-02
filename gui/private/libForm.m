function libForm(fig,lib)
% LIBFORM  show the selected material in the form; fields are editable only for project materials (library entries are added
% to the project first); the Statistics tab lists its imported statistics.
% Module: gui (private)  |  used by: libList, guiMaterialLibrary
m = getappdata(fig,'model'); scope = getappdata(lib,'scope');
[names,rows,src] = libRows(m,scope); nm = get(findall(lib,'Tag','libList'),'Value');
k = find(strcmp(names,nm),1); sch = materialSchema(); ed = strcmp(scope,'project') && ~isempty(k);
set(findall(lib,'Tag','libName'),'Value',ternary(isempty(k),'',nm),'Editable',ternary(ed,'on','off'));
set(findall(lib,'Tag','libSource'),'Text',ternary(isempty(k),'',[ternary(ed,'Project material','Not in the project: Add to project to use or edit it') ' · ' src{max(k,1)}]));
for j = 1:numel(sch)
    v = 0; if ~isempty(k), v = rows{k,j + 1}; end
    set(findall(lib,'Tag',['libF_' sch(j).prop]),'Value',v,'Editable',ternary(ed,'on','off'));
end
h = m.matHyg(strcmp(m.matHyg.name,nm),:);                             % per-material k3 / D3 / Mm (project materials only)
for p = {'k3','D3','Mm'}
    v = 0; if ed && height(h) == 1, v = h.(p{1}); end
    set(findall(lib,'Tag',['libH_' p{1}]),'Value',v,'Editable',ternary(ed,'on','off'));
end
st = m.matStats(strcmp(m.matStats.material,nm),:);
set(findall(lib,'Tag','libStats'),'Data',[st.property num2cell([st.mean st.sd st.n]) st.source]);
end
