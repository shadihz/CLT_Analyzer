function Hc = lamEnv(m,Mt,Lt)
% LAMENV  environment struct for cltAnalyze from the model's environment inputs m.env and the per-material values m.matHyg
% (old GUI readEnv and diffusionProfile; the comma lists k3 / D3 / Mm became material form fields in plan W2b S2).
% Module: gui (private)  |  used by: modelLaminate
e = m.env;
Hc = struct('on',logical(e.on),'T',e.T,'Tsf',e.Tsf,'Mc',e.Mc,'Tref',23,'degrade',logical(e.degrade),'insitu',logical(e.insitu));
if Hc.Mc < 0, error('Moisture content must be >= 0.'); end
Hc.dTz = e.dTz; Hc.k3 = lamHygList(m.matHyg,Mt.name,'k3','Conductivity k3',e.dTz ~= 0);   % temperature gradient (roadmap E5)
if ~(Hc.on && strcmp(e.moist,'diffusion')), return; end
[Dk,Mk] = moistureData(Mt.name,Hc.T + 273.15,e.RH);                  % moisture profile after the exposure (roadmap E5 stage B)
d = lamHygList(m.matHyg,Mt.name,'D3','Diffusivity D3',true); s = lamHygList(m.matHyg,Mt.name,'Mm','Saturation moisture Mm',true);
if ~isempty(d), Dk = d; end
if ~isempty(s), Mk = s; end
if any(isnan([Dk; Mk])), error('Moisture diffusion: give D3 and Mm for every material (published data only for T300/Fiberite 1034).'); end
rho = Mt.rho(:); Hc.Mprof = fickSolve(Lt.t,Dk(Lt.mat),Mk(Lt.mat),rho(Lt.mat),Hc.Mc,e.faces,max(e.days,1e-6)*86400);
end
