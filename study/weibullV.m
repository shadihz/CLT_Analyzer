function V = weibullV(n,p)
% WEIBULLV  tolerance factor V of the two-parameter Weibull basis value, B = q exp(-V / (beta sqrt(n))) (CMH-17 8.3.6.6.2);
%   p = 0.10 (B-basis) or 0.01 (A-basis). n = 2..15: tables (NCAMP Table 2-2 = CMH-17 Tables 8.5.8 / 8.5.9); n >= 16: the approximation
%   printed in CMH-17 Eqs. 8.5.8(h), 8.5.9 and NCAMP Eqs. 45, 46 (as STAT17 computes it). NaN for n < 2.
% Module: study (public)  |  used by: basisValues, validation
if n < 2, V = NaN; return; end
if n <= 15, T = basisTables(); V = T.V(n - 1,2 + (p < 0.05)); return; end
if p < 0.05, V = 6.649 + exp(2.55 - 0.526*log(n) + 4.76/n); else, V = 3.803 + exp(1.79 - 0.516*log(n) + 5.1/(n - 1)); end
end
