function [L,W] = bvPositive(xs,kB,kA)
% Module: study (private)  |  used by: basisValues
% lognormal (L) and two-parameter Weibull (W, maximum likelihood on data scaled by the largest value: no overflow) models of the sorted
% sample xs with their Anderson-Darling OSL and basis values; NaN fields when a value is not positive (both) or all values are equal
% (Weibull); kB, kA the normal tolerance factors of n
nanM = @(f) cell2struct(num2cell(NaN(numel(f),1)),f,1);
L = nanM({'osl','ad','adstar','mu','sigma','B','A'}); W = nanM({'osl','ad','adstar','scale','shape','B','A'});
if ~all(xs > 0), return; end
lx = log(xs); [ad,ads,osl] = bvAD(lx); mu = mean(lx); sg = std(lx);
L = struct('osl',osl,'ad',ad,'adstar',ads,'mu',mu,'sigma',sg,'B',exp(mu - kB*sg),'A',exp(mu - kA*sg));
if ~(xs(1) < xs(end)), return; end
n = numel(xs); i = (1:n)'; y = xs/xs(end); ly = log(y);
b = fzero(@(b) sum(y.^b.*ly)/sum(y.^b) - 1/b - mean(ly),[0.05 1e4]); a = xs(end)*mean(y.^b)^(1/b);
z = (xs/a).^b; ad = sum((1 - 2*i)/n.*(log(1 - exp(-z)) - flipud(z))) - n; ads = (1 + 0.2/sqrt(n))*ad;
osl = 1/(1 + exp(-0.10 + 1.24*log(ads) + 4.48*ads));
W = struct('osl',osl,'ad',ad,'adstar',ads,'scale',a,'shape',b, ...
    'B',a*0.10536^(1/b)*exp(-weibullV(n,0.10)/(b*sqrt(n))),'A',a*0.01005^(1/b)*exp(-weibullV(n,0.01)/(b*sqrt(n))));
end
