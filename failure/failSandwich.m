function sf = failSandwich(R,L,sgx,sgy,tau,press,sgxy)
% FAILSANDWICH  sandwich failure modes that ply criteria cannot see (roadmap D3). Formulas: Hexcel, HexWeb Honeycomb Sandwich Design Technology.
%   sf = failSandwich(R,L,sgx,sgy,tau,press,sgxy)  R, L from cltAnalyze / makeLaminate; sgx, sgy ply-surface stresses in plate axes (N x 2 plies, one row per load state or plate element);
%   tau = core shear stress (N x 1, or N x number of cores) [MPa]; press = surface pressure [MPa].  sf.on false without a core.
%   sf.name, sf.FI (worst value per mode, 1 = failure), sf.at (row of that value), sf.note (cell array). Modes: face wrinkling 0.5(Gc Ec Ef)^(1/3) on each face in x and y,
%   intracell buckling 2 Ef (tf/s)^2 (honeycomb only), shear crimping N = tc Gc per unit width, core shear tau/S, core crushing press/Xc. Several cores: each core with the layers
%   between it and the next core or outer surface as its faces, worst value reported. 'Face wrinkling' (Hoff with its knock-down) is the design check, per direction.
%   'Wrinkling, layered face' is the estimate without knock-down from the face bending stiffness, for any load direction (Fagerberg and Zenkert 2005 eq. 10: P = 1.5(2 D11 Ec Gc)^(1/3) on the worst strip); sgxy optional shear stress.
%   Elastic estimates of first failure. Face rupture is the ply criteria; debonding is the delamination index at the face/core interface (plateRecover).
% Module: failure (public)
sf = struct('on',false,'name',{{}},'FI',[],'at',[],'note',{{}});
ic = find(R.Me.Ez(L.mat) > 0); if isempty(ic), return; end
sf.on = true; n = numel(L.t); Me = R.Me; Nst = size(sgx,1); gaps = find(diff(ic(:)) > 1); blk1 = ic([1; gaps + 1]); blk2 = ic([gaps; numel(ic)]); nb = numel(blk1);
if size(tau,2) == 1, tau = repmat(tau(:),1,nb); end
stiffF = Inf; sf.tfMin = 0; sf.EfMin = 0; names = {'Face wrinkling','Intracell buckling','Shear crimping','Core shear','Core crushing (surface pressure)','Wrinkling, layered face (no knock-down)'}; vals = zeros(Nst,6); hasCell = false; dAll = zeros(1,nb); tcAll = dAll;
for b = 1:nb
    c1 = blk1(b); c2 = blk2(b); m = L.mat(c1); tc = R.z(c2+1) - R.z(c1); tcAll(b) = tc;
    lo = 1; if b > 1, lo = blk2(b-1) + 1; end
    hi = n; if b < nb, hi = blk1(b+1) - 1; end
    faces = {lo:c1-1, c2+1:hi}; wr = zeros(Nst,2); ib = wr; Nc = wr; pl = wr; zc = [0 0];
    for fk = 1:2
        ly = faces{fk};
        if isempty(ly), sf.note{end+1} = sprintf('Core %d has one face missing: only the other face is checked.',b); continue; end %#ok<AGROW>
        Af = zeros(3); for k = ly, Af = Af + R.Qb(:,:,k)*(R.z(k+1) - R.z(k)); end
        tf = R.z(ly(end)+1) - R.z(ly(1)); af = inv(Af); Ef = [1/(tf*af(1,1)) 1/(tf*af(2,2))]; zc(fk) = (R.z(ly(end)+1) + R.z(ly(1)))/2;
        sx = zeros(Nst,1); sy = sx;
        for k = ly, w = (R.z(k+1) - R.z(k))/tf; sx = sx + w*(sgx(:,2*k-1) + sgx(:,2*k))/2; sy = sy + w*(sgy(:,2*k-1) + sgy(:,2*k))/2; end
        Gc = [Me.G13(m) Me.G23(m)]*1e3; Ec = Me.Ez(m)*1e3;
        wr(:,fk) = max(-sx/(0.5*(Gc(1)*Ec*Ef(1))^(1/3)),-sy/(0.5*(Gc(2)*Ec*Ef(2))^(1/3)));
        if Me.cell(m) > 0, ib(:,fk) = max(-sx/Ef(1),-sy/Ef(2))/(2*(tf/Me.cell(m))^2); hasCell = true; end
        Nc(:,fk) = max(-sx*tf/(tc*Gc(1)),-sy*tf/(tc*Gc(2)));
        Df = zeros(3); sxy = zeros(Nst,1);
        for k = ly
            Df = Df + R.Qb(:,:,k)*((R.z(k+1) - zc(fk))^3 - (R.z(k) - zc(fk))^3)/3;
            if nargin >= 7, sxy = sxy + (R.z(k+1) - R.z(k))/tf*(sgxy(:,2*k-1) + sgxy(:,2*k))/2; end
        end
        for th = 0:5:175
            c = cosd(th); s = sind(th);
            D11 = c^4*Df(1,1) + s^4*Df(2,2) + 2*c^2*s^2*(Df(1,2) + 2*Df(3,3)) + 4*c^3*s*Df(1,3) + 4*c*s^3*Df(2,3);
            Pcr = 1.5*(2*D11*Ec*(c^2*Gc(1) + s^2*Gc(2)))^(1/3);
            pl(:,fk) = max(pl(:,fk),-(sx*c^2 + sy*s^2 + 2*sxy*c*s)*tf/Pcr);
        end
        if tf*min(Ef) < stiffF, stiffF = tf*min(Ef); sf.tfMin = tf; sf.EfMin = min(Ef); end
    end
    dAll(b) = zc(2) - zc(1);
    vals = max(vals,[max(wr,[],2), max(ib,[],2), sum(Nc,2), tau(:,b)/Me.S(m), press/Me.Xc(m)*ones(Nst,1), max(pl,[],2)]);
end
for v = 1:6
    if v == 2 && ~hasCell, continue; end
    [fi,at] = max(max(vals(:,v),0)); sf.name{end+1} = names{v}; sf.FI(end+1) = fi; sf.at(end+1) = at;
end
sf.d = dAll(1); sf.tc = sum(tcAll);
end
