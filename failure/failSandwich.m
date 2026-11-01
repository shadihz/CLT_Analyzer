function sf = failSandwich(R,L,sgx,sgy,tau,press)
% FAILSANDWICH  sandwich failure modes that ply criteria cannot see (roadmap D3). Formulas: Hexcel, HexWeb Honeycomb Sandwich Design Technology.
%   sf = failSandwich(R,L,sgx,sgy,tau,press)  R, L from cltAnalyze / makeLaminate; sgx, sgy ply-surface stresses in plate axes (N x 2 plies, one row per load state or plate element);
%   tau = core shear stress (N x 1) [MPa]; press = surface pressure [MPa].  sf.on false without a core.
%   sf.name, sf.FI (worst value per mode, 1 = failure), sf.at (row of that value), sf.note (cell array). Modes: face wrinkling 0.5(Gc Ec Ef)^(1/3) on each face in x and y,
%   intracell buckling 2 Ef (tf/s)^2 (honeycomb only), shear crimping N = tc Gc per unit width, core shear tau/S, core crushing press/Xc. Elastic estimates of first failure, indicative only.
%   Face rupture is the ply criteria; debonding is the delamination index at the face/core interface (plateRecover).
% Module: failure (public)
sf = struct('on',false,'name',{{}},'FI',[],'at',[],'note',{{}});
ic = find(R.Me.Ez(L.mat) > 0); if isempty(ic), return; end
if any(diff(ic) ~= 1), sf.note{end+1} = 'Several separate core layers: only the span from the first to the last core is checked as one core (shortcut: upgrade when multi-core panels are needed).'; end
sf.on = true; n = numel(L.t); m = L.mat(ic(1)); Me = R.Me; tc = R.z(ic(end)+1) - R.z(ic(1)); Nst = size(sgx,1);
d = (R.z(ic(end)+1) + R.z(end))/2 - (R.z(ic(1)) + R.z(1))/2;                         % distance between the face centres
faces = {1:ic(1)-1, ic(end)+1:n}; wr = zeros(Nst,2); ib = wr; Nc = zeros(Nst,2);
for fk = 1:2
    ly = faces{fk}; if isempty(ly), sf.note{end+1} = 'One face is missing: only the other face is checked.'; continue; end
    Af = zeros(3); for k = ly, Af = Af + R.Qb(:,:,k)*(R.z(k+1) - R.z(k)); end
    tf = sum(diff(R.z([ly(1) ly(end)+1]))); af = inv(Af); Ef = [1/(tf*af(1,1)) 1/(tf*af(2,2))];
    sx = zeros(Nst,1); sy = sx;
    for k = ly, w = (R.z(k+1) - R.z(k))/tf; sx = sx + w*(sgx(:,2*k-1) + sgx(:,2*k))/2; sy = sy + w*(sgy(:,2*k-1) + sgy(:,2*k))/2; end
    Gc = [Me.G13(m) Me.G23(m)]*1e3; Ec = Me.Ez(m)*1e3;
    wr(:,fk) = max(-sx/(0.5*(Gc(1)*Ec*Ef(1))^(1/3)),-sy/(0.5*(Gc(2)*Ec*Ef(2))^(1/3)));
    if Me.cell(m) > 0, ib(:,fk) = max(-sx/Ef(1),-sy/Ef(2))/(2*(tf/Me.cell(m))^2); end
    Nc(:,fk) = max(-sx*tf/(tc*Gc(1)),-sy*tf/(tc*Gc(2)));
end
vals = {max(wr,[],2),'Face wrinkling'; max(ib,[],2),'Intracell buckling'; sum(Nc,2),'Shear crimping'; tau(:)/Me.S(m),'Core shear'; press/Me.Xc(m)*ones(Nst,1),'Core crushing (surface pressure)'};
for v = 1:size(vals,1)
    if v == 2 && Me.cell(m) <= 0, continue; end
    [fi,at] = max(max(vals{v,1},0)); sf.name{end+1} = vals{v,2}; sf.FI(end+1) = fi; sf.at(end+1) = at;
end
sf.d = d; sf.tc = tc;
end
