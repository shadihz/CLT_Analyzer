function o = pmcOptions(opt,P,M,N)
% Module: study (private)  |  used by: plateMonteCarlo, reliability
% options of plateMonteCarlo with their defaults, checked by pmcCheck
o = struct('out',{{'w','fpf'}},'solve',@plateSolve,'kappa',5/6,'seed',1,'prog',[],'path','auto','corr',[]);
map = {'out','out'; 'solve','solve'; 'kappa','kappa'; 'seed','seed'; 'progress','prog'; 'path','path'; 'corr','corr'};
for k = 1:size(map,1), if isfield(opt,map{k,1}), o.(map{k,2}) = opt.(map{k,1}); end, end
o.out = cellstr(o.out);
pmcCheck(o,P,M,N);
end
