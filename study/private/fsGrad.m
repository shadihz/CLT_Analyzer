function [gu,dg,nE] = fsGrad(g,u,h)
% Module: study (private)  |  used by: formSorm
% value and central finite-difference gradient of g at u (2n + 1 evaluations)
n = numel(u); gu = g(u); dg = zeros(1,n);
for i = 1:n, e = zeros(1,n); e(i) = h; dg(i) = (g(u + e) - g(u - e))/(2*h); end
nE = 2*n + 1;
end
