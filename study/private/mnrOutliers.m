function [out,mnr,crit] = mnrOutliers(x)
% Module: study (private)  |  used by: basisValues, basisPooled
% maximum normed residual test at 5 % (CMH-17 8.3.3.1, critical values 8.5.7), repeated on the rest after each outlier: out = indices
% of the outliers (sorted); mnr, crit = statistic and critical value of the first pass on all the data
x = x(:); out = []; idx = (1:numel(x))'; mnr = NaN; crit = NaN;
while numel(idx) > 2
    y = x(idx); ny = numel(y); [mx,j] = max(abs(y - mean(y))/std(y));
    nu = ny - 2; tq = sqrt(nu*(1/betaincinv(0.05/ny,nu/2,0.5) - 1)); c = (ny - 1)/sqrt(ny)*sqrt(tq^2/(ny - 2 + tq^2));
    if isnan(mnr), mnr = mx; crit = c; end
    if mx > c, out(end+1) = idx(j); idx(j) = []; else, break; end %#ok<AGROW>
end
out = sort(out);
end
