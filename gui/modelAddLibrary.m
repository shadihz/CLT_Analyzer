function [m,added,skipped] = modelAddLibrary(m,names)
% MODELADDLIBRARY  add library materials (by name) to the project materials; names already in the project are skipped.
% Module: gui (public)  |  used by: modelExample, guiMaterialLibrary
lib = materialLibrary(); sch = materialSchema(); added = 0; skipped = 0;
for k = 1:numel(names)
    if any(strcmp(m.mats(:,1),names{k})), skipped = skipped + 1; continue; end
    id = find(strcmp(lib(:,2),names{k}),1);
    if isempty(id), error('Library material not found: %s',names{k}); end
    m.mats(end+1,:) = lib(id,[2 sch.lib]); added = added + 1;
end
end
