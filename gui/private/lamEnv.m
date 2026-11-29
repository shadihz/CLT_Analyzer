function Hc = lamEnv(e,Mt,Lt)
% LAMENV  environment struct for cltAnalyze from the model's environment inputs e (old GUI readEnv and diffusionProfile).
% Module: gui (private)  |  used by: modelLaminate
Hc = struct('on',logical(e.on),'T',e.T,'Tsf',e.Tsf,'Mc',e.Mc,'Tref',23,'degrade',logical(e.degrade),'insitu',logical(e.insitu));
if Hc.Mc < 0, error('Moisture content must be >= 0.'); end
Hc.dTz = e.dTz; Hc.k3 = numList(e.k3,'Conductivities k3');               % temperature gradient (roadmap E5)
if ~(Hc.on && strcmp(e.moist,'diffusion')), return; end
[Dk,Mk] = moistureData(Mt.name,Hc.T + 273.15,e.RH); nmt = numel(Mt.name);   % moisture profile after the exposure (roadmap E5 stage B)
d = numList(e.D3,'Diffusivities D3'); m = numList(e.Mm,'Saturation moisture Mm');
if ~isempty(d), if numel(d) ~= nmt, error('Give one diffusivity D3 per material (%d).',nmt); end, Dk = d(:); end
if ~isempty(m), if numel(m) ~= nmt, error('Give one saturation moisture Mm per material (%d).',nmt); end, Mk = m(:); end
if any(isnan([Dk; Mk])), error('Moisture diffusion: give D3 and Mm for every material (published data only for T300/Fiberite 1034).'); end
rho = Mt.rho(:); Hc.Mprof = fickSolve(Lt.t,Dk(Lt.mat),Mk(Lt.mat),rho(Lt.mat),Hc.Mc,e.faces,max(e.days,1e-6)*86400);
end
