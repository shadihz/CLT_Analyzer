function [B,A] = basisFromStats(m,s,n)
% BASISFROMSTATS  normal B- and A-basis values from a mean, SD and sample size (CMH-17 single sample, STAT17 factors; roadmap F4).
%   [B,A] = basisFromStats(m,s,n)  B = m - kB s, A = m - kA s; NaN when n < 2 or s is not given.
% Module: study (public)  |  used by: <GUI>, validation
B = NaN; A = NaN;
if ~(n >= 2) || ~isfinite(s), return; end
[kB,kA] = normalK(round(n)); B = m - kB*s; A = m - kA*s;
end
