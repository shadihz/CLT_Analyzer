function opt = stackOptions(opt,plate,loads)
% Module: study (private)  |  used by: stackSearch
% defaults and refusals of stackSearch (roadmap X34)
d = struct('plies',16,'single',false,'angles',[0 45 -45 90],'stacks',[0 0; 45 -45; 90 90],'balanced',false,'objective','failure', ...
    'sf',1,'t',0.125,'mn',6,'exactMax',1e5,'top',10,'ga',struct('pop',100,'gens',600,'stall',150,'restarts',5,'seed',1,'mut',2,'agree',3,'maxRestarts',10));
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
for f = fieldnames(d.ga)', if ~isfield(opt.ga,f{1}), opt.ga.(f{1}) = d.ga.(f{1}); end, end
n = opt.plies; if ~(n >= 2 && n <= 200 && n == round(n)) || (~opt.single && mod(n,4)), error('stackSearch:plies','Plies: a whole number 2 to 200; a multiple of 4 for symmetric 2-ply stacks.'); end
if ~any(strcmp(opt.objective,{'failure','buckling','both'})), error('stackSearch:objective','Objective: failure, buckling or both.'); end
if ~strcmp(opt.objective,'failure') && isempty(plate), error('stackSearch:plate','The buckling objectives need the plate (a, b).'); end
if size(loads,1) ~= 6, error('stackSearch:loads','Loads: 6 rows (Nx Ny Nxy Mx My Mxy), one column per load case.'); end
end
