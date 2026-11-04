function c = compositions(n,k)
% Module: study (private)  |  used by: layupOptimise
% all k-tuples of non-negative integers summing to n (number of stacks of each kind in the half laminate)
if k == 1, c = n; return; end
c = zeros(0,k);
for i = n:-1:0, r = compositions(n - i,k - 1); c = [c; repmat(i,size(r,1),1) r]; end %#ok<AGROW>
end
