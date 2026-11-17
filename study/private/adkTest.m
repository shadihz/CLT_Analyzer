function [A,crit] = adkTest(x,g)
% Module: study (private)  |  used by: basisPooled
% k-sample Anderson-Darling statistic of the groups g (CMH-17 8.3.2.2(a), Scholz and Stephens 1987, midranks for ties) and its critical
% values at alpha = 0.01, 0.025, 0.05 (8.3.2.2(b)-(j)): the groups come from one population when A < crit
x = x(:); [~,~,gi] = unique(g(:)); k = max(gi); n = numel(x); ni = accumarray(gi,1);
if k < 2, error('basisPooled:batches','The k-sample Anderson-Darling test needs at least two batches.'); end
z = unique(x); h = sum(x' == z,2); H = sum(x' < z,2) + h/2; A = 0;
for i = 1:k
    xi = x(gi == i)'; F = sum(xi < z,2) + sum(xi == z,2)/2;
    A = A + sum(h.*(n*F - ni(i)*H).^2./(H.*(n - H) - n*h/4))/ni(i);
end
A = A*(n - 1)/(n^2*(k - 1));
S = sum(1./ni); T = sum(1./(1:n - 1)); [I,J] = meshgrid(1:n - 2,2:n - 1); gg = sum(1./((n - I(J > I)).*J(J > I)));
a = (4*gg - 6)*(k - 1) + (10 - 6*gg)*S; b = (2*gg - 4)*k^2 + 8*T*k + (2*gg - 14*T - 4)*S - 8*T + 4*gg - 6;
c = (6*T + 2*gg - 2)*k^2 + (4*T - 4*gg + 6)*k + (2*T - 6)*S + 4*T; d = (2*T + 6)*k^2 - 4*T*k;
s = sqrt((a*n^3 + b*n^2 + c*n + d)/((n - 1)*(n - 2)*(n - 3)*(k - 1)^2));
crit = 1 + s*([2.326 1.960 1.645] + [1.822 1.149 0.678]/sqrt(k - 1) + [-0.396 -0.391 -0.362]/(k - 1));
end
