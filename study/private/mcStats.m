function R = mcStats(lam,ult,X,names,par)
% Module: study (private)  |  used by: monteCarlo
% Monte Carlo result: probability of failure P(lam <= 1), mean, CoV, nonparametric B- and A-basis values (NaN if N is too small),
% drivers = correlation of each input with lam
nr = size(X,2); N = numel(lam);
ok = isfinite(lam); sL = sort(lam(ok)); nOk = numel(sL);
rB = basisRank(nOk,0.1,0.95); rA = basisRank(nOk,0.01,0.95); Bv = NaN; Av = NaN;
if rB > 0, Bv = sL(rB); end
if rA > 0, Av = sL(rA); end
drv = NaN(1,nr);
for j = 1:nr, if std(X(ok,j)) > 0, c = corrcoef(X(ok,j),lam(ok)); drv(j) = c(1,2); end, end
R = struct('lam',lam,'ult',ult,'X',X,'names',{names},'par',par,'pof',mean(lam <= 1),'mean',mean(sL),'cov',std(sL)/mean(sL), ...
    'B',Bv,'A',Av,'rB',rB,'rA',rA,'drivers',drv,'N',N);
end
