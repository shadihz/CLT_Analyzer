function D = bbdDesign(k)
% Module: study (private)  |  used by: doeDesign
% Box-Behnken 1960 runs without centre points: every pair of factors at the four +-1 combinations, the other factors at 0
pr = nchoosek(1:k,2); D = zeros(4*size(pr,1),k);
for p = 1:size(pr,1), D(4*p-3:4*p,pr(p,:)) = [-1 -1; 1 -1; -1 1; 1 1]; end
end
