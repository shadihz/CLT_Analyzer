function R = basisValues(x,opt)
% BASISVALUES  B- and A-basis values of one sample of test data, CMH-17-1H single-sample (unstructured) procedure (roadmap F2 stage C).
%   R = basisValues(x,opt)  opt.modcv true: also the modified-CV normal values (CMH-17 8.4.4: CV* = 6 % below 4 %, CV/2 + 4 % below 8 %).
%   Outliers: maximum normed residual test at 5 %, repeated on the rest after each outlier; flagged (R.outliers, indices), not removed.
%   Models: normal, lognormal, two-parameter Weibull (maximum likelihood), each with the Anderson-Darling OSL; nonparametric (rank for
%   n >= 29 / 299, Hanson-Koopmans below). Choice as CMH-17 8.3.6.5.4: normal if its OSL > 0.05, else the better of Weibull and
%   lognormal above 0.05, else nonparametric. Batches are not considered (pooling, ANOVA: roadmap X26). Non-positive data: no
%   lognormal or Weibull model.
%   R: n, mean, sd, cv [%], outliers, normal / lognormal / weibull (osl, ad, adstar, parameters, B, A), nonpar (method, rB, kB, kA, B, A),
%   modcv (cv, B, A), chosen, B, A.
% Module: study (public)  |  used by: <GUI>, validation
if nargin < 2, opt = struct(); end
x = x(:);
if numel(x) < 2 || any(~isfinite(x)), error('basisValues:data','Basis values need at least 2 finite values.'); end
n = numel(x); xs = sort(x); m = mean(x); s = std(x); T = basisTables();
if n < 16, kB = T.K(n - 1,2); kA = T.K(n - 1,3);              % normal factors as STAT17 / NCAMP: table below 16, CMH-17 Eqs. 8.5.10, 8.5.11 above
else, kB = 1.282 + exp(0.958 - 0.520*log(n) + 3.19/n); kA = 2.326 + exp(1.34 - 0.522*log(n) + 3.87/n); end
R = struct('n',n,'mean',m,'sd',s,'cv',100*s/m);
out = []; idx = (1:n)';                                   % maximum normed residual, critical value CMH-17 8.5.7
while numel(idx) > 2
    y = x(idx); ny = numel(y); [mx,j] = max(abs(y - mean(y))/std(y));
    nu = ny - 2; tq = sqrt(nu*(1/betaincinv(0.05/ny,nu/2,0.5) - 1));
    if mx > (ny - 1)/sqrt(ny)*sqrt(tq^2/(ny - 2 + tq^2)), out(end+1) = idx(j); idx(j) = []; else, break; end %#ok<AGROW>
end
R.outliers = sort(out);
Phi = @(z) 0.5*erfc(-z/sqrt(2)); i = (1:n)';
    function [ad,ads,osl] = adNormal(v)
        F = Phi((v - mean(v))/std(v)); ad = sum((1 - 2*i)/n.*(log(F) + log(1 - flipud(F)))) - n;
        ads = (1 + 4/n - 25/n^2)*ad; osl = 1/(1 + exp(-0.48 + 0.78*log(ads) + 4.58*ads));
    end
[ad,ads,osl] = adNormal(xs);
R.normal = struct('osl',osl,'ad',ad,'adstar',ads,'mean',m,'sd',s,'B',m - kB*s,'A',m - kA*s);
nanM = @(f) cell2struct(num2cell(NaN(numel(f),1)),f,1);
if all(x > 0)
    lx = log(xs); [ad,ads,osl] = adNormal(lx); mu = mean(lx); sg = std(lx);
    R.lognormal = struct('osl',osl,'ad',ad,'adstar',ads,'mu',mu,'sigma',sg,'B',exp(mu - kB*sg),'A',exp(mu - kA*sg));
    y = xs/xs(end); ly = log(y);                          % Weibull maximum likelihood on scaled data (no overflow)
    if xs(1) < xs(end)
        b = fzero(@(b) sum(y.^b.*ly)/sum(y.^b) - 1/b - mean(ly),[0.05 1e4]); a = xs(end)*mean(y.^b)^(1/b);
        z = (xs/a).^b; ad = sum((1 - 2*i)/n.*(log(1 - exp(-z)) - flipud(z))) - n; ads = (1 + 0.2/sqrt(n))*ad;
        osl = 1/(1 + exp(-0.10 + 1.24*log(ads) + 4.48*ads));
        R.weibull = struct('osl',osl,'ad',ad,'adstar',ads,'scale',a,'shape',b, ...
            'B',a*0.10536^(1/b)*exp(-weibullV(n,0.10)/(b*sqrt(n))),'A',a*0.01005^(1/b)*exp(-weibullV(n,0.01)/(b*sqrt(n))));
    else
        R.weibull = nanM({'osl','ad','adstar','scale','shape','B','A'});
    end
else
    R.lognormal = nanM({'osl','ad','adstar','mu','sigma','B','A'}); R.weibull = nanM({'osl','ad','adstar','scale','shape','B','A'});
end
np = struct('method','','rB',NaN,'kB',NaN,'kA',NaN,'B',NaN,'A',NaN);
if n >= 29, np.method = 'rank'; np.rB = basisRank(n,0.10,0.95); np.B = xs(np.rB);
else
    np.method = 'Hanson-Koopmans'; r = T.hkB(n - 1,2); np.rB = r; np.kB = T.hkB(n - 1,3);
    if xs(r) > xs(1), np.B = xs(r)*(xs(1)/xs(r))^np.kB; end
end
if n >= 299, np.A = xs(basisRank(n,0.01,0.95));
else
    np.kA = T.hkA(find(T.hkA(:,1) <= n,1,'last'),2);       % between tabulated n: the next lower one (larger k, conservative)
    if xs(n) > xs(1), np.A = xs(n)*(xs(1)/xs(n))^np.kA; end
end
R.nonpar = np;
if isfield(opt,'modcv') && opt.modcv
    cv = s/m; if cv < 0.04, cvs = 0.06; elseif cv < 0.08, cvs = cv/2 + 0.04; else, cvs = cv; end
    R.modcv = struct('cv',100*cvs,'B',m - kB*cvs*m,'A',m - kA*cvs*m);
end
if R.normal.osl > 0.05, R.chosen = 'normal';
else
    o = [R.weibull.osl R.lognormal.osl]; o(isnan(o)) = 0; [om,io] = max(o);
    if om > 0.05, nm = {'weibull','lognormal'}; R.chosen = nm{io}; else, R.chosen = 'nonparametric'; end
end
if strcmp(R.chosen,'nonparametric'), R.B = np.B; R.A = np.A; else, R.B = R.(R.chosen).B; R.A = R.(R.chosen).A; end
end
