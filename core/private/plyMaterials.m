function idx = plyMaterials(M,matSel,n)
% Module: core (private)  |  used by: makeLaminate
% material index (n x 1) of every ply: matSel = one name or one numeric index for all plies, or one name or index per ply;
% wrong counts and unknown names or indices are refused (independent check 2026-11-13, rows CS5, CS6)
if ischar(matSel), matSel = repmat({matSel},1,n); end
if isnumeric(matSel)
    idx = matSel(:);
    if isscalar(idx), idx = repmat(idx,n,1); end                % one index for all plies, like one name or one thickness
    if numel(idx) ~= n || any(idx < 1 | idx > numel(M.E1) | idx ~= round(idx))
        error('makeLaminate:matIndex','Give one material index (1 ... %d) for all plies or one per ply (%d).',numel(M.E1),n);
    end
    return
end
if numel(matSel) ~= n, error('makeLaminate:matCount','Give one material name for all plies or one per ply (%d), not %d.',n,numel(matSel)); end
idx = zeros(n,1);
for k = 1:n
    id = find(strcmp(M.name,matSel{k}),1);
    if isempty(id), error('makeLaminate:notFound','Material "%s" is not in M.',matSel{k}); end
    idx(k) = id;
end
end
