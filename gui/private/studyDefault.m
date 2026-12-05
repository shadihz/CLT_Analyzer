function s = studyDefault()
% STUDYDEFAULT  the study settings of a new model = the old GUI's start-up Studies tab; fields = the old model file's study part
% (kind, par, target, from, to, n, out, delta, rv, mcN, seed, ult, data, modcv, corr).
% Module: gui (private)  |  used by: modelNew, modelImportOld
s = struct('kind','Parameter sweep','par','Ply angle (group)','target','1','from',0,'to',90,'n',13,'out','Ex','delta',5, ...
    'rv',{{'Material property','1 Xt','weibull',8; 'Material property','1 Yt','weibull',10; 'Load component','1','lognormal',10}}, ...
    'mcN',2000,'seed',1,'ult',false,'data',{{''}},'modcv',false,'corr','');
end
