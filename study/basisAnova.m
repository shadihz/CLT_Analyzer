function V = basisAnova(x,b)
% BASISANOVA  ANOVA basis values of data whose batches differ (CMH-17-1H 8.3.6, one-way random effects; NCAMP eqns 52-60; roadmap X26).
%   V = basisAnova(x,batch)  V: mean, msb, mse, nEff (effective batch size), S, TB, TA (tolerance limit factors), B, A.
%   CMH-17 does not recommend ANOVA values with fewer than five batches (they can be very conservative).
% Module: study (public)  |  used by: <GUI>, basisPooled, validation
x = x(:); [~,~,gi] = unique(b(:)); k = max(gi); n = numel(x);
if k < 2, error('basisAnova:batches','ANOVA basis values need at least two batches.'); end
ni = accumarray(gi,1); xb = accumarray(gi,x)./ni; m = mean(x);
SSB = sum(ni.*xb.^2) - n*m^2; MSB = SSB/(k - 1); MSE = (sum(x.^2) - n*m^2 - SSB)/(n - k);
np = (n - sum(ni.^2)/n)/(k - 1); S = sqrt(MSB/np + (np - 1)/np*MSE); u = max(MSB/MSE,1); w = sqrt(u/(u + np - 1));
[kB0,kA0] = normalK(n); [kB1,kA1] = normalK(k);
T = @(k0,k1) (k0 - k1/sqrt(np) + (k1 - k0)*w)/(1 - 1/sqrt(np));
V = struct('mean',m,'msb',MSB,'mse',MSE,'nEff',np,'S',S,'TB',T(kB0,kB1),'TA',T(kA0,kA1));
V.B = m - V.TB*S; V.A = m - V.TA*S;
end
