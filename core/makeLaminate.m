function L = makeLaminate(M,matSel,angles,t)
% MAKELAMINATE  laminate struct (bottom ply first) for the calculation modules.
%   L = makeLaminate(M,'T300/5208 carbon/epoxy',[0 45 -45 90 90 -45 45 0],0.125)
%   matSel: one name for all plies, a cell array with one name per ply, or numeric indices into M.
%   t: scalar or one thickness [mm] per ply.
% Module: core (public)
n = numel(angles);
idx = plyMaterials(M,matSel,n);
if isscalar(t), t = repmat(t,1,n); end
if numel(t) ~= n, error('makeLaminate:thickness','Give one thickness for all plies or one per ply (%d), not %d.',n,numel(t)); end
L.mat = idx(:); L.th = angles(:); L.t = t(:);
end
