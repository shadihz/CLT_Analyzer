function par = mcWeibull(r,mu,cv)
% Module: study (private)  |  used by: mcDist
% Weibull [scale shape]: given directly, or from the mean and CoV (shape from the CoV, asymptotic for a tiny CoV)
if hasField(r,'shape')
    if ~(r.shape > 0) || ~hasField(r,'scale') || ~(r.scale > 0), error('monteCarlo:rv','Weibull needs scale > 0 and shape > 0.'); end
    par = [r.scale, r.shape]; return
end
if ~(cv >= 0) || mu <= 0, error('monteCarlo:rv','Weibull needs a positive mean and CoV >= 0.'); end
if cv == 0, k = Inf; elseif cv < 1e-3, k = pi/(sqrt(6)*cv);   % asymptotic: the Gamma difference loses digits
else, k = exp(fzero(@(lk) sqrt(gamma(1 + 2/exp(lk))/gamma(1 + 1/exp(lk))^2 - 1) - cv,[log(0.1) log(2000)])); end
par = [mu/gamma(1 + 1/k), k];
end
