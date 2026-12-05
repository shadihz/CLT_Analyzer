function [sP,pof,B,A] = studyBasisLam(lam)
% STUDYBASISLAM  sorted finite load factors, probability of failure at the applied load (lam <= 1) and the nonparametric B- and
% A-basis load factors (90 % / 95 %, 99 % / 95 %; NaN with too few samples) of a Monte Carlo run (old GUI stMonteCarlo).
% Module: gui (private)  |  used by: studyMC
sP = sort(lam(isfinite(lam))); n = numel(sP); pof = mean(lam <= 1);
rB = basisRank(n,0.1,0.95); B = NaN; if rB > 0, B = sP(rB); end
rA = basisRank(n,0.01,0.95); A = NaN; if rA > 0, A = sP(rA); end
end
