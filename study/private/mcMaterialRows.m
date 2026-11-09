function MeA = mcMaterialRows(MeS,M,X,rv,isStr,stiff)
% Module: study (private)  |  used by: monteCarlo
% one material row per sample and material (stacked for one failure evaluation); a sampled strength keeps the environmental
% retention of its material
N = numel(MeS); nm = numel(M.name);
MeA = MeS{1}; fn = fieldnames(MeA)';
for f = fn
    v = MeA.(f{1}); if numel(v) ~= nm, continue; end
    if iscell(v) || ~stiff, MeA.(f{1}) = repmat(v(:),N,1); else, MeA.(f{1}) = reshape(cell2mat(cellfun(@(m) m.(f{1})(:),MeS,'UniformOutput',false)),[],1); end
end
for j = find(isStr)
    r = rv(j); q = (0:N-1)'*nm + r.mat; MeA.(r.prop)(q) = MeA.(r.prop)(q).*X(:,j)/M.(r.prop)(r.mat);
end
end
