function rv = rvFromStats(stats,names)
% RVFROMSTATS  Monte Carlo random inputs from imported material statistics (roadmap F4 -> F2 stage B).
%   rv = rvFromStats(stats,names)  stats: table from importMaterialCSV; names: material names of the table rows (row = mat index).
%   One input per property with SD > 0: strengths (Xt Xc Yt Yc S Zt ILSS) two-parameter Weibull, the rest normal; cov = SD / mean.
% Module: study (public)  |  used by: <GUI>, validation
str = {'Xt','Xc','Yt','Yc','S','Zt','ILSS'};
rv = struct('kind',{},'mat',{},'prop',{},'dist',{},'cov',{});
for k = 1:height(stats)
    j = find(strcmp(names,stats.material{k}),1);
    if isempty(j) || ~(stats.sd(k) > 0) || stats.mean(k) == 0, continue; end
    d = 'normal'; if ismember(stats.property{k},str), d = 'weibull'; end
    rv(end+1) = struct('kind','mat','mat',j,'prop',stats.property{k},'dist',d,'cov',stats.sd(k)/abs(stats.mean(k))); %#ok<AGROW>
end
end
