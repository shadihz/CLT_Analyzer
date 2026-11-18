function k = kFactor(n,p,conf,nu)
% KFACTOR  one-sided tolerance factor of the normal distribution: mean - k sd lies below the p-quantile with confidence conf
%   (B-basis p = 0.10, A-basis p = 0.01, conf = 0.95; CMH-17 Tables 8.5.10 / 8.5.11). k = t / sqrt(n), t the conf-quantile of the
%   noncentral t distribution with n - 1 degrees of freedom and noncentrality z(1-p) sqrt(n); numerical integration, no toolbox.
%   k = kFactor(n,p,conf,nu)  nu degrees of freedom instead of n - 1 (the pooled factor: nu = N - r, CMH-17 8.3.5.5.1.1; X72).
% Module: study (public)  |  used by: basisValues, validation
persistent cache
if isempty(cache), cache = containers.Map('KeyType','char','ValueType','double'); end
if nargin < 4, nu = n - 1; end
key = sprintf('%d_%.10g_%.10g_%d',n,p,conf,nu); if isKey(cache,key), k = cache(key); return; end
d = sqrt(2)*erfinv(1 - 2*p)*sqrt(n);              % exact z; CMH-17 Table 8.5.10 used 1.282 (6.157 at n = 3, exact 6.155)
F = @(t) integral(@(u) 0.5*erfc(-(t*sqrt(u/nu) - d)/sqrt(2)).*exp((nu/2 - 1)*log(u) - u/2 - nu/2*log(2) - gammaln(nu/2)),0,Inf, ...
    'AbsTol',1e-13,'RelTol',1e-11);                          % P(T <= t) = E[Phi(t sqrt(V/nu) - d)], V chi-square with nu degrees of freedom
hi = d + 1; while F(hi) < conf, hi = 2*hi; end
k = fzero(@(t) F(t) - conf,[d hi])/sqrt(n); cache(key) = k;
end
