function R = monteCarlo(M,L,loads,H,F,rv,N,opt)
% MONTECARLO  first-ply (and optionally ultimate) load factor of the laminate with random inputs (roadmap F2 stage B).
%   R = monteCarlo(M,L,loads,H,F,rv,N,opt)  rv: struct array, one random input each:
%     kind 'mat' (mat, prop), 'load' (comp 1..6), 'thick' or 'angle' (plies; angles keep their signs);
%     dist 'normal' | 'lognormal' (mean, default the current value, and cov) | 'weibull' (scale and shape, or mean and cov).
%   Inputs are independent unless opt.corr is given. Normal draws of a material property or thickness that come out <= 0 are drawn
%   again (slight truncation; with correlation the whole sample is drawn again).
%   opt: corr (correlation matrix, one row per random input, roadmap F4 stage B: Gaussian copula, i.e. correlated standard normal
%   scores mapped through each input's distribution; rho is the correlation of the normal scores, exact for normal inputs; an
%   identity matrix gives the independent run), seed (default 1, private random stream), ult (true: ultimate load factor too, progressive damage, about 13 ms per sample),
%   progress (function of the done fraction, called every 50 samples on the per-sample path; returns true to stop).
%   Strength and load inputs only: stresses superposed from unit loads and one stacked failure evaluation (fast); a random modulus,
%   thickness or angle: one lamination analysis per sample. A sampled strength keeps the environmental retention of its material.
%   R: lam (first-ply load factor per sample), ult, X (samples), names, par (normal mean sd | lognormal mu sigma | weibull scale shape),
%   pof = P(lam <= 1), mean, cov, B, A (nonparametric basis values of lam, NaN if N is too small), rB, rA, drivers (correlation with lam), N.
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): mcBase / mcDist per input, mcCorr, mcIndependent or mcCorrelated, mcStress, mcMaterialRows, mcUltimate, mcStats.
if nargin < 8, opt = struct(); end
seed = 1; if isfield(opt,'seed'), seed = opt.seed; end
doUlt = isfield(opt,'ult') && opt.ult; prog = []; if isfield(opt,'progress'), prog = opt.progress; end
nm = numel(M.name); nr = numel(rv); par = zeros(nr,2); names = cell(nr,1); dist = cell(nr,1); isStr = false(1,nr);
for j = 1:nr
    [base_,names{j},isStr(j)] = mcBase(rv(j),M,L,loads);
    par(j,:) = mcDist(rv(j),base_); dist{j} = rv(j).dist;
end
[C,Lc] = mcCorr(opt,nr);
st = RandStream('mt19937ar','Seed',seed);
if isempty(C), X = mcIndependent(st,N,dist,par,rv); else, X = mcCorrelated(st,N,dist,par,rv,Lc); end
kinds = {rv.kind}; stiff = any(~isStr & ~strcmp(kinds,'load'));
LD = repmat(reshape(loads,1,[]),N,1);
for j = find(strcmp(kinds,'load')), LD(:,rv(j).comp) = X(:,j); end
R0 = cltAnalyze(M,L,loads,0,H); nS = size(R0.sigMm,1);
S = mcStress(M,L,H,LD,X,rv,isStr,stiff,R0,prog,doUlt);
N = S.done; X = X(1:N,:); LD = LD(1:N,:); q_ = 1:N*nS;
MeA = mcMaterialRows(S.MeS(1:N),M,X,rv,isStr,stiff);
mrow = kron((0:N-1)'*nm,ones(nS,1)) + repmat(R0.mrow(:),N,1);
[~,SR] = failCalc(S.sM(q_,:),S.sH(q_,:),S.eM(q_,:),S.eH(q_,:),mrow,MeA,F,F.crit); lam = min(reshape(SR,nS,N),[],1)';
ult = [];
if doUlt
    [ult,N] = mcUltimate(M,L,H,F,LD,X,rv,isStr,prog); lam = lam(1:N); X = X(1:N,:);
end
R = mcStats(lam,ult,X,names,par);
end
