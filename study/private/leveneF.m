function [F,Fc] = leveneF(z,g)
% Module: study (private)  |  used by: poolSelect
% Levene's test about the median (CMH-17 8.3.4.1, Brown and Forsythe 1974): one-way F of w = |z - median of its group|, and the 5 %
% critical value of F(k - 1, N - k)
z = z(:); [~,~,gi] = unique(g(:)); k = max(gi); N = numel(z); ni = accumarray(gi,1);
med = accumarray(gi,z,[],@median); w = abs(z - med(gi)); wb = accumarray(gi,w)./ni;
F = (N - k)/(k - 1)*sum(ni.*(wb - mean(w)).^2)/sum((w - wb(gi)).^2);
q = betaincinv(0.95,(k - 1)/2,(N - k)/2); Fc = (N - k)*q/((k - 1)*(1 - q));
end
