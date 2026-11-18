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
%   Steps (study/private): bvAD, bvPositive, bvNonpar, bvChoose; mnrOutliers, normalK, basisTables, modCV (roadmap X73).
if nargin < 2, opt = struct(); end
x = x(:);
if numel(x) < 2 || any(~isfinite(x)), error('basisValues:data','Basis values need at least 2 finite values.'); end
n = numel(x); xs = sort(x); m = mean(x); s = std(x); T = basisTables(); [kB,kA] = normalK(n);   % normal factors as STAT17 / NCAMP
R = struct('n',n,'mean',m,'sd',s,'cv',100*s/m);
R.outliers = mnrOutliers(x);                           % maximum normed residual, critical value CMH-17 8.5.7
[ad,ads,osl] = bvAD(xs);
R.normal = struct('osl',osl,'ad',ad,'adstar',ads,'mean',m,'sd',s,'B',m - kB*s,'A',m - kA*s);
[R.lognormal,R.weibull] = bvPositive(xs,kB,kA);
R.nonpar = bvNonpar(xs,T);
if isfield(opt,'modcv') && opt.modcv
    c = modCV(100*s/m); cvs = c/100; R.modcv = struct('cv',c,'B',m - kB*cvs*m,'A',m - kA*cvs*m);
end
R = bvChoose(R);
end
