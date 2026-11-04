function [kB,kA] = normalK(n)
% Module: study (private)  |  used by: basisValues, basisFromStats
% one-sided normal tolerance factors as STAT17 / NCAMP: table below n = 16, the CMH-17 approximations (Eqs. 8.5.10, 8.5.11) above
if n < 16, T = basisTables(); kB = T.K(n - 1,2); kA = T.K(n - 1,3);
else, kB = 1.282 + exp(0.958 - 0.520*log(n) + 3.19/n); kA = 2.326 + exp(1.34 - 0.522*log(n) + 3.87/n); end
end
