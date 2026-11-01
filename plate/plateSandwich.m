function sf = plateSandwich(Rec,R,L,press,Fpt,cw,span)
% PLATESANDWICH  sandwich failure modes of a plate result (roadmap D3): failSandwich over all elements, core shear from the interlaminar shear at each core's interfaces.
%   sf = plateSandwich(Rec,R,L,press,Fpt,cw,span)  Rec = plateRecover result, press = largest surface pressure [MPa]. Removed elements (NaN) are ignored.
%   Optional local load: largest point load Fpt [N] on a contact width cw [mm], span [mm]: indentation (sandwichBeamCollapse, a beam formula, so an estimate on a plate) and core crushing Fpt/(cw^2 Xc).
% Module: plate (public)  |  used by: <GUI>, validation
ic = find(R.Me.Ez(L.mat) > 0); n = numel(L.t); act = isfinite(Rec.Nx); gaps = find(diff(ic(:)) > 1); blk1 = ic([1; gaps + 1]); blk2 = ic([gaps; numel(ic)]); tau = zeros(nnz(act),numel(blk1));
for b = 1:numel(blk1)
    for k = [blk1(b) - 1, blk2(b)]
        if k >= 1 && k < n, tau(:,b) = max(tau(:,b),hypot(Rec.txz(act,k),Rec.tyz(act,k))); end
    end
end
sf = failSandwich(R,L,Rec.sgx(act,:),Rec.sgy(act,:),tau,press,Rec.stxy(act,:));
xa = Rec.xc(act); ya = Rec.yc(act); sf.x = xa(sf.at); sf.y = ya(sf.at);
if nargin >= 7 && cw > 0 && Fpt > 0
    m = L.mat(ic(1)); Me = R.Me; c = sum(L.t(ic));
    Pc = sandwichBeamCollapse(cw,sf.tfMin,c,span,sf.EfMin,1,Me.Ez(m)*1e3,Me.G13(m)*1e3,Me.Xc(m),Me.S(m));
    sf.name = [sf.name {'Indentation (point load)','Core crushing (point load)'}]; sf.FI = [sf.FI Fpt/Pc(4) Fpt/(cw^2*Me.Xc(m))]; sf.at = [sf.at 1 1]; sf.x = [sf.x(:); NaN; NaN]; sf.y = [sf.y(:); NaN; NaN];
end
end
