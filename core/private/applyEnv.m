function [Me,H] = applyEnv(M,H)
% Module: core (private)  |  used by: cltAnalyze
% environment-adjusted material set Me and completed environment struct H
% (degradation uses each material's own Tg0; H.factor / H.Tgw are per-material vectors)
if ~isfield(M,'G13'), M.G13 = M.G12; end            % legacy material sets without transverse shear data
if ~isfield(M,'G23'), M.G23 = M.E2/2.8; end
if ~isfield(M,'Ez'), M.Ez = zeros(size(M.E1)); M.cell = zeros(size(M.E1)); end   % material sets without sandwich core data
Me = M; nm = numel(M.E1);
if H.on, H.dT = H.T - H.Tsf; H.dC = H.Mc/100; else, H.dT = 0; H.dC = 0; end
if ~isfield(H,'dTz') || isempty(H.dTz) || ~H.on, H.dTz = 0; end       % top minus bottom face temperature (roadmap E5); H.T is the bottom face
H.Mret = H.Mc; if isfield(H,'Mprof') && ~isempty(H.Mprof), H.Mret = max(H.Mprof.M(:,end)); end   % diffusion: degradation at the wettest point
H.Thot = H.T + max(H.dTz,0);                            % degradation and the Tg check use the hottest face (conservative)
f = ones(nm,1); Tgw = inf(nm,1);
for i = 1:nm
    [f(i),Tgw(i)] = retention(H.Thot,H.Mret,M.Tg0(i),H.Tref);
end
H.Tgw = Tgw;
if H.on && H.degrade, H.factor = f; else, H.factor = ones(nm,1); end
Me.E2 = M.E2.*H.factor; Me.G12 = M.G12.*H.factor; Me.G13 = M.G13.*H.factor; Me.G23 = M.G23.*H.factor;
Me.Yt = M.Yt.*H.factor; Me.Yc = M.Yc.*H.factor; Me.S = M.S.*H.factor;
Me.Zt = M.Zt.*H.factor; Me.ILSS = M.ILSS.*H.factor;
end
