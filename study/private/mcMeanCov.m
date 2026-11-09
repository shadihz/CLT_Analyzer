function [mu,cv] = mcMeanCov(r,base)
% Module: study (private)  |  used by: mcDist
% mean (default: the current value base) and CoV (NaN when not given) of random input r
mu = base; if hasField(r,'mean'), mu = r.mean; end
cv = NaN; if hasField(r,'cov'), cv = r.cov; end
end
