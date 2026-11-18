function lam = loBuckle(Dv,ev,CM,setOf,shearOnly,isBound)
% Module: study (private)  |  used by: layupOptimise
% buckling factor of the layup optimisation for Dv = [D11 D12+2D66 D22]: the closed-form modes CM of the load sets without shear, and for
% the sets with shear the Galerkin factor (galerkinBuckling, ev.opt.mn half-waves each way) or, with ev.opt.shearModel = 'strip', the
% infinite-strip factor of Jing et al. 2015 (loShearStrip). shearOnly: the sets with shear alone; isBound: an upper bound (strip model)
sh = ev.loads(3,:) ~= 0; lam = Inf;
if nargin < 5 || ~shearOnly, lam = min([Inf; CM(~sh(setOf),:)*Dv(:)]); end
strip = strcmp(ev.opt.shearModel,'strip'); bnd = nargin > 5 && isBound;
for s = find(sh)
    if strip, ls = loShearStrip(Dv,ev.b,ev.loads(3,s),CM(setOf == s,:)*Dv(:),bnd);
    else, ls = galerkinBuckling(Dv,ev.a,ev.b,ev.loads(1:3,s),ev.opt.mn); end
    lam = min(lam,ls);
end
end
