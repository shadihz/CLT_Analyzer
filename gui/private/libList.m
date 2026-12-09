function libList(fig,lib,pick)
% LIBLIST  fill the library list for the scope and the search text (name or source, case-insensitive); keeps the selected
% material when it is still listed, else selects pick (optional) or the first one; then shows its form.
% Module: gui (private)  |  used by: libScope, libAction, guiMaterialLibrary
[names,~,src] = libRows(getappdata(fig,'model'),getappdata(lib,'scope'));
q = lower(strtrim(get(findall(lib,'Tag','libSearch'),'Value')));
if ~isempty(q), keep = contains(lower(names),q) | contains(lower(src),q); names = names(keep); end
lst = findall(lib,'Tag','libList'); old = lst.Value; if ~ischar(old), old = ''; end   % nothing selected: Value is {}
if nargin > 2, old = pick; end
lst.Items = names(:)';
k = find(strcmp(names,old),1); if isempty(k), k = 1; end       % a removed or filtered-out material: the first one
if ~isempty(names), lst.Value = names{k}; end
libForm(fig,lib);
end
