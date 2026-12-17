function opt = ddOptions(opt,loads,H)
% Module: study (private)  |  used by: ddSearch
% defaults and refusals of ddSearch
d = struct('step',1,'zeros',0,'t',0.125,'sf',1,'buckleCases',1:size(loads,2),'mn',6,'refine',true,'real',0);
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
ddRefuse(opt,loads,H);
end
