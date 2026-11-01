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
col = @(j) cell2mat(lib(idx,j));
M.name = lib(idx,2);
M.E1 = col(3); M.E2 = col(4); M.G12 = col(5); M.nu12 = col(6);
M.Xt = col(7); M.Xc = col(8); M.Yt = col(9); M.Yc = col(10); M.S = col(11);
M.a1 = col(12)*1e-6; M.a2 = col(13)*1e-6; M.b1 = col(14); M.b2 = col(15);
M.Tg0 = col(16); M.rho = col(17); M.Zt = col(18); M.ILSS = col(19);
M.GIc = col(20)*1e-3; M.GIIc = col(21)*1e-3;
M.G13 = col(22); M.G23 = col(23); M.Ez = col(25); M.cell = col(26);
end
