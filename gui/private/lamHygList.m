function v = lamHygList(T,names,prop,label,needed)
% LAMHYGLIST  one value of a per-material property (k3, D3 or Mm of table T = m.matHyg, 0 = not given) per project material,
% in material order: every material given -> column vector; none given -> [] (the solver's default); some given -> [] when the
% value is not needed now, else refused with the missing materials (the old GUI's "give one per material").
% Module: gui (private)  |  used by: lamEnv
[in,k] = ismember(names(:),T.name); v = zeros(numel(names),1); v(in) = T.(prop)(k(in));
if all(v > 0), return; end
if needed && any(v > 0)
    error('%s (material form): give it for every project material or for none; missing: %s.',label,strjoin(names(~(v > 0)),', '));
end
v = [];
end
