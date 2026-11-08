function M = libraryMaterial(names)
% LIBRARYMATERIAL  material struct (the format used by all calculation modules) from library names.
%   M = libraryMaterial('T300/5208 carbon/epoxy')   or   M = libraryMaterial({'name1','name2'})
%   Units inside M: GPa, MPa, 1/K, N/mm (GIc, GIIc), kg/m3 - same conversions as the GUI table.
% Module: materials (public)
if ischar(names), names = {names}; end
lib = materialLibrary(); idx = zeros(numel(names),1);
for k = 1:numel(names)
    id = find(strcmp(lib(:,2),names{k}),1);
    if isempty(id), error('libraryMaterial:notFound','Material "%s" is not in the library.',names{k}); end
    idx(k) = id;
end
M.name = lib(idx,2);
for p = materialSchema()', M.(p.prop) = cell2mat(lib(idx,p.lib))*p.toStruct; end
end
