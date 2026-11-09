function Mp = pfPlyRows(M,L)
% Module: failure (private)  |  used by: progressiveFailure
% one material row per ply, so that each ply can be discounted on its own
Mp = M; fn = fieldnames(M); nm = numel(M.E1);
for f = 1:numel(fn)
    v = M.(fn{f});
    if numel(v) == nm, v = v(L.mat(:)); Mp.(fn{f}) = v(:); end
end
end
