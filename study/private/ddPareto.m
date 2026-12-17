function f = ddPareto(R,L)
% Module: study (private)  |  used by: ddSearch
% rows not dominated in (R, L) (both larger is better; L NaN counts as -Inf)
L(isnan(L)) = -Inf; n = numel(R); keep = true(n,1);
for k = 1:n, keep(k) = ~any(R >= R(k) & L >= L(k) & (R > R(k) | L > L(k))); end
f = find(keep);
end
