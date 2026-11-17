function [dist,par,names,Lc] = relInputs(rv,M,L,loads,isP,opt)
% Module: study (private)  |  used by: reliability
% distributions, parameters, names and the copula factor of the random inputs (as monteCarlo / plateMonteCarlo: mcBase, mcDist,
% mcCorr); on the plate, kind 'load' is the load scale factor (current value 1); independent inputs: Lc = identity
nr = numel(rv); par = zeros(nr,2); names = cell(nr,1); dist = {rv.dist}';
for j = 1:nr
    if isP && strcmp(rv(j).kind,'load'), base = 1; names{j} = 'load scale'; else, [base,names{j}] = mcBase(rv(j),M,L,loads); end
    par(j,:) = mcDist(rv(j),base);
end
C = []; if isfield(opt,'corr'), C = opt.corr; end
[~,Lc] = mcCorr(struct('corr',C),nr); if isempty(Lc), Lc = eye(nr); end
end
