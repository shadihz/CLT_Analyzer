function [ro,G] = shearFitLS(g,t,G,d,free)
% Module: core (private)  |  used by: fitShearLaw
% least squares on the stress (as the stored Soden 1998 fits), G fixed or fitted too (free); start from the law through two points
k = find(d > 1e-6*g);
if numel(k) >= 2, r0 = shearTwoPoint(t,d,k(max(1,round(numel(k)/3))),k(end)); else, r0 = [t(k(end))/d(k(end))^(1/3) 3]; end
if ~(r0(2) > 1.05) || ~isfinite(r0(1)), r0 = [max(t)*2, 3]; end
p = [log(r0(1)) log(r0(2) - 1)]; if free, p(3) = log(G); end
if free, sse = @(q) sum((shearLaw(g,exp(q(3)),[exp(q(1)) 1 + exp(q(2))]) - t).^2);
else,    sse = @(q) sum((shearLaw(g,G,[exp(q(1)) 1 + exp(q(2))]) - t).^2); end
op = optimset('TolX',1e-13,'TolFun',1e-20*sum(t.^2),'MaxIter',4e4,'MaxFunEvals',8e4,'Display','off');
for rep = 1:3, p = fminsearch(sse,p,op); end                      % restarts polish the simplex
ro = [exp(p(1)) 1 + exp(p(2))]; if free, G = exp(p(3)); end
end
