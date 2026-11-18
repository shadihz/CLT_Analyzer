function M = twoMaterials(M1,M2)
% concatenate two single-material structs into one material set
M = M1; f = fieldnames(M1);
for k = 1:numel(f)
    if strcmp(f{k},'name'), M.name = [M1.name; M2.name]; else, M.(f{k}) = [M1.(f{k}); M2.(f{k})]; end
end
end
