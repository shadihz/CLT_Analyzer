function v = hygImport(e,n)
% HYGIMPORT  the old comma lists e.k3, e.D3, e.Mm of an old model file's environment as columns of an n x 3 matrix (one row per
% material, 0 = not given); a list with another number of values than materials is refused with the reason.
% Module: gui (private)  |  used by: envImport
v = zeros(n,3); p = {'k3','D3','Mm'};
for k = 1:3
    if ~isfield(e,p{k}), continue; end
    x = numList(e.(p{k}),p{k});
    if ~isempty(x) && numel(x) ~= n, error('%s in the model file: %d values for %d materials.',p{k},numel(x),n); end
    if ~isempty(x), v(:,k) = x(:); end
end
end
