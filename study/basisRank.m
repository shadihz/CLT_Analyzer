function r = basisRank(n,p,conf)
% BASISRANK  rank of the nonparametric basis value: the r-th smallest of n values lies below the p-quantile with confidence conf
%   (B-basis p = 0.1, A-basis p = 0.01, conf = 0.95, CMH-17 Tables 8.5.12 / 8.5.13); 0 if n is too small (B: n < 29, A: n < 299).
%   Exact binomial: the largest r with P(Binomial(n,p) >= r) >= conf; P(Binomial <= k) = betainc(1 - p, n - k, k + 1).
% Module: study (public)  |  used by: monteCarlo, validation
r = 0;
while r < n && 1 - betainc(1 - p,n - r,r + 1) >= conf
    r = r + 1;
end
end
