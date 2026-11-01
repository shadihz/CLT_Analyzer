function d = compareResults(a,b)
% COMPARERESULTS  largest relative difference between the numeric fields two result structs share.
%   0 = identical. Used after loading a model to prove that the results reproduce the saved ones.
% Module: modelio (public)
d = 0;
f = intersect(fieldnames(a),fieldnames(b));
for k = 1:numel(f)
    x = a.(f{k}); y = b.(f{k});
    if isstruct(x) && isstruct(y)
        d = max(d,compareResults(x,y));
    elseif (isnumeric(x) || islogical(x)) && (isnumeric(y) || islogical(y))
        if ~isequal(size(x),size(y)), d = Inf; return; end
        x = double(x(:)); y = double(y(:));
        d = max([d; abs(x - y)./max(abs(x),eps)]);
    end
end
end
