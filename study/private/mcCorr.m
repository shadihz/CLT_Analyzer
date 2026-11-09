function [C,Lc] = mcCorr(opt,nr)
% Module: study (private)  |  used by: monteCarlo
% checked correlation matrix opt.corr (nr x nr, symmetric, unit diagonal, |rho| <= 1, positive definite) and its Cholesky factor;
% C = [] for independent inputs (also for an identity matrix: the same stream as without opt.corr)
C = []; Lc = []; if isfield(opt,'corr'), C = opt.corr; end
if isempty(C), return; end
if ~isequal(size(C),[nr nr]), error('monteCarlo:corr','%s',sprintf('The correlation matrix must be %d x %d (one row and column per random input).',nr,nr)); end
if any(abs(C - C') > 1e-12,'all'), error('monteCarlo:corr','The correlation matrix must be symmetric.'); end
if any(abs(diag(C) - 1) > 1e-12), error('monteCarlo:corr','The correlation matrix needs 1 on its diagonal.'); end
if any(abs(C) > 1,'all'), error('monteCarlo:corr','A correlation must lie between -1 and 1.'); end
[Lc,p] = chol(C); if p > 0, error('monteCarlo:corr','The correlation matrix is not positive definite (the correlations contradict each other).'); end
if isequal(C,eye(nr)), C = []; end
end
