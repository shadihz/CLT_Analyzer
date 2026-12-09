function m = envImport(m,in)
% ENVIMPORT  the environment of an old model file into m.env (old models: uniform temperature, uniform moisture; old GUI apEnv) and its
% comma lists k3 / D3 / Mm (one value per material row) into the per-material table m.matHyg (hygImport; plan W2b S2).
% Module: gui (private)  |  used by: modelImportOld
e = in.env; n = m.env;
n.on = logical(e.on); n.T = e.T; n.Tsf = e.Tsf; n.Mc = e.Mc; n.degrade = logical(e.degrade); n.insitu = isfield(e,'insitu') && logical(e.insitu);
n.dTz = 0; if isfield(e,'dTz'), n.dTz = e.dTz; end
n.moist = 'uniform'; if isfield(e,'moist'), n.moist = e.moist; n.RH = e.RH; n.days = e.days; n.faces = e.faces; end
m.env = n; nm = m.mats(:,1); v = hygImport(e,numel(nm));
m.matHyg = m.matHyg([],:); if any(v(:)), m.matHyg = table(nm(:),v(:,1),v(:,2),v(:,3),'VariableNames',{'name','k3','D3','Mm'}); end
end
