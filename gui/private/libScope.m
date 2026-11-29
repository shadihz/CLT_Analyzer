function libScope(fig,lib,scope)
% LIBSCOPE  switch the library list to 'project', 'library' or 'mine' (the scope button is shown bold).
% Module: gui (private)  |  used by: guiMaterialLibrary
setappdata(lib,'scope',scope);
tags = {'libScopeProject','libScopeLibrary','libScopeMine'}; sc = {'project','library','mine'};
for k = 1:3, set(findall(lib,'Tag',tags{k}),'FontWeight',ternary(strcmp(sc{k},scope),'bold','normal')); end
libList(fig,lib);
end
