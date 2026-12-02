function o = pkOptions(opt,L)
% PKOPTIONS  options of puckDamage with their defaults; opt.p is required ([p+ p-], or one row per material -> one per ply surface).
% Module: failure (private)  |  used by: puckDamage
if ~isfield(opt,'p') || size(opt.p,2) ~= 2, error('puckDamage:p','Give opt.p = [p+ p-], the inclination parameters of the ply (see puckIFF), or one row per material.'); end
o = struct('gmax',0.2,'etaMin',1e-3,'nstep',50,'maxStep',400,'wedgeStop',true); f = fieldnames(opt);
for k = 1:numel(f), o.(f{k}) = opt.(f{k}); end
if size(o.p,1) > 1, o.p = repelem(o.p(L.mat(:),:),2,1); end
end
