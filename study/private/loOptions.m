function [opt,st] = loOptions(opt,loads)
% Module: study (private)  |  used by: layupOptimise
% options of layupOptimise with their defaults, checked loads (6 rows, in-plane only) and objective; st = balanced 2-ply stacks
% (from opt.angles when given: 0_2, 90_2, +-theta)
d = struct('objective','both','plies',16,'stacks',[0 0; 45 -45; 90 90],'angles',[],'t',0.125,'contig',4,'min10',false,'outer45',false,'no090',false, ...
    'maxShare',0,'sf',1,'mn',10,'top',5,'maxNodes',5e6,'designs',[]);
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
if size(loads,1) ~= 6, error('layupOptimise:input','Loads must have 6 rows (Nx Ny Nxy Mx My Mxy).'); end
if any(any(loads(4:6,:) ~= 0)), error('layupOptimise:input','Moments are not supported: the optimisation uses in-plane loads Nx, Ny, Nxy.'); end
if ~any(strcmp(opt.objective,{'buckling','failure','both','minplies','stiffness'})), error('layupOptimise:input','%s',sprintf('Unknown objective ''%s''.',opt.objective)); end
if ~isempty(opt.angles)
    ua = unique(abs(opt.angles(:)))'; opt.stacks = [ua' ua'.*(1 - 2*~ismember(ua,[0 90]))'];
end
st = opt.stacks; if size(st,2) ~= 2 || any(st(:,1) ~= -st(:,2) & ~(st(:,1) == st(:,2) & ismember(st(:,1),[0 90]))), error('layupOptimise:input','Each stack must be balanced: [0 0], [90 90] or [theta -theta].'); end
end
