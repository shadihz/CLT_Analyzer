function f = paretoFront(R,L)
% PARETOFRONT  indices of the points not dominated in (R, L), both larger is better (roadmap X33): a point is dominated by another
%   at least as good in both and better in one; equal points do not dominate each other; L NaN counts as -Inf.
% Module: study (public)  |  used by: ddSearch, validation
L(isnan(L)) = -Inf; n = numel(R); keep = true(n,1);
for k = 1:n, keep(k) = ~any(R >= R(k) & L >= L(k) & (R > R(k) | L > L(k))); end
f = find(keep);
end
