function L = makeLaminate(M,matSel,angles,t)
% MAKELAMINATE  laminate struct (bottom ply first) for the calculation modules.
%   L = makeLaminate(M,'T300/5208 carbon/epoxy',[0 45 -45 90 90 -45 45 0],0.125)
%   matSel: one name for all plies, a cell array with one name per ply, or numeric indices into M.
%   t: scalar or one thickness [mm] per ply.
% Module: core (public)
n = numel(angles);
if ischar(matSel), matSel = repmat({matSel},1,n); end
if isnumeric(matSel)
    idx = matSel(:);
else
    idx = zeros(n,1);
    for k = 1:n
        id = find(strcmp(M.name,matSel{k}),1);
        if isempty(id), error('makeLaminate:notFound','Material "%s" is not in M.',matSel{k}); end
        idx(k) = id;
    end
end
if isscalar(t), t = repmat(t,1,n); end
L.mat = idx(:); L.th = angles(:); L.t = t(:);
end
