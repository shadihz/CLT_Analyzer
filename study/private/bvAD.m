function [ad,ads,osl] = bvAD(v)
% Module: study (private)  |  used by: basisValues, bvPositive
% Anderson-Darling test of the normal model on sorted values v (CMH-17 8.3.6.5.1.2): statistic, adjusted statistic, observed
% significance level (also the lognormal model, on log values)
n = numel(v); i = (1:n)'; F = 0.5*erfc(-((v - mean(v))/std(v))/sqrt(2));
ad = sum((1 - 2*i)/n.*(log(F) + log(1 - flipud(F)))) - n;
ads = (1 + 4/n - 25/n^2)*ad; osl = 1/(1 + exp(-0.48 + 0.78*log(ads) + 4.58*ads));
end
