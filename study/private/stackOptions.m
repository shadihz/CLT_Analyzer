function opt = stackOptions(opt,plate,loads)
% Module: study (private)  |  used by: stackSearch
% defaults and refusals of stackSearch (roadmap X34)
d = struct('plies',16,'single',false,'angles',[0 45 -45 90],'stacks',[0 0; 45 -45; 90 90],'balanced',false,'objective','failure', ...
    'sf',1,'t',0.125,'mn',6,'exactMax',1e5,'top',10,'ga',struct('pop',100,'gens',600,'stall',150,'restarts',5,'seed',1,'mut',2,'agree',3,'maxRestarts',10));
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
for f = fieldnames(d.ga)', if ~isfield(opt.ga,f{1}), opt.ga.(f{1}) = d.ga.(f{1}); end, end
stackRefuse(opt,plate,loads);
end
