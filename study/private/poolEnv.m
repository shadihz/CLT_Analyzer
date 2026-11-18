function E = poolEnv(x,b)
% Module: study (private)  |  used by: basisPooled
% one environment: MNR per batch ([mean sd n MNR critical] and the outlier flag), MNR over the environment, k-sample Anderson-Darling
% test of the batches (pass at alpha 0.025), single-point values, ANOVA values when the batches differ
bs = unique(b); G = zeros(numel(bs),5); o = false(1,numel(bs));
for i = 1:numel(bs), y = x(b == bs(i)); [ob,m,c] = mnrOutliers(y); G(i,:) = [mean(y) std(y) numel(y) m c]; o(i) = ~isempty(ob); end
[A,crit] = adkTest(x,b); V = [];
if A >= crit(2), V = basisAnova(x,b); end
E = struct('x',x,'b',b,'xmod',modTransform(x,b),'n',numel(x),'mean',mean(x),'sd',std(x),'cv',100*std(x)/mean(x),'batches',G,'batchOutlier',o, ...
    'outliers',mnrOutliers(x),'adk',struct('stat',A,'crit',crit,'pass',A < crit(2)),'single',basisValues(x),'anova',V,'decision','');
end
