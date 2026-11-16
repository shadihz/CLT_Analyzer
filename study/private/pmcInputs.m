function [X,names,par,isStr,isLd] = pmcInputs(rv,M,L,N,o)
% Module: study (private)  |  used by: plateMonteCarlo
% samples of the random inputs (as monteCarlo: mcBase, mcDist, Gaussian copula with o.corr); kind 'load' is the plate's load scale
% factor (current value 1)
nr = numel(rv); par = zeros(nr,2); names = cell(nr,1); isStr = false(1,nr); isLd = false(1,nr);
for j = 1:nr
    isLd(j) = isfield(rv,'kind') && strcmp(rv(j).kind,'load');
    if isLd(j), base = 1; names{j} = 'load scale'; else, [base,names{j},isStr(j)] = mcBase(rv(j),M,L,zeros(6,1)); end
    par(j,:) = mcDist(rv(j),base);
end
[C,Lc] = mcCorr(struct('corr',o.corr),nr);
st = RandStream('mt19937ar','Seed',o.seed); dist = {rv.dist}';
if isempty(C), X = mcIndependent(st,N,dist,par,rv); else, X = mcCorrelated(st,N,dist,par,rv,Lc); end
end
