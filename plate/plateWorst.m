function [idx,val] = plateWorst(v,kind,N)
% PLATEWORST  the N worst elements of an element field (roadmap C5).
%   [idx,val] = plateWorst(v,kind,N)  kind 'max' largest first (failure and delamination indices), 'min' smallest first (strength ratio),
%   'abs' largest magnitude first (other fields). NaN (cutouts) are left out; fewer than N when the field has fewer values.
% Module: plate (public)  |  used by: <GUI>, validation
v = v(:); ok = find(~isnan(v));
switch kind
    case 'max', [~,o] = sort(v(ok),'descend');
    case 'min', [~,o] = sort(v(ok),'ascend');
    case 'abs', [~,o] = sort(abs(v(ok)),'descend');
    otherwise, error('plateWorst:kind','kind must be ''max'', ''min'' or ''abs''.');
end
idx = ok(o(1:min(N,numel(o)))); val = v(idx);
end
