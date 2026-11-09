function par = mcDist(r,base)
% Module: study (private)  |  used by: monteCarlo
% distribution parameters of random input r: normal [mean sd], lognormal [mu sigma], weibull [scale shape]; mean defaults to base
[mu,cv] = mcMeanCov(r,base);
if ~hasField(r,'dist'), error('monteCarlo:rv','Random input without a distribution.'); end
switch r.dist
    case 'normal',    if ~(cv >= 0), error('monteCarlo:rv','CoV must be 0 or more.'); end, par = [mu, cv*abs(mu)];
    case 'lognormal', if ~(cv >= 0) || mu <= 0, error('monteCarlo:rv','Lognormal needs a positive mean and CoV >= 0.'); end, s = sqrt(log(1 + cv^2)); par = [log(mu) - s^2/2, s];
    case 'weibull',   par = mcWeibull(r,mu,cv);
    otherwise, error('monteCarlo:rv','%s',sprintf('Unknown distribution ''%s''.',r.dist));
end
end
