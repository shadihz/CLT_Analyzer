function sf = plateSandwich(Rec,R,L,press)
% PLATESANDWICH  sandwich failure modes of a plate result (roadmap D3): failSandwich over all elements, core shear from the interlaminar shear at each core's interfaces.
%   sf = plateSandwich(Rec,R,L,press)  Rec = plateRecover result, press = largest surface pressure [MPa]. Removed elements (NaN) are ignored.
% Module: plate (public)  |  used by: <GUI>, validation
ic = find(R.Me.Ez(L.mat) > 0); n = numel(L.t); act = isfinite(Rec.Nx); gaps = find(diff(ic(:)) > 1); blk1 = ic([1; gaps + 1]); blk2 = ic([gaps; numel(ic)]); tau = zeros(nnz(act),numel(blk1));
for b = 1:numel(blk1)
    for k = [blk1(b) - 1, blk2(b)]
        if k >= 1 && k < n, tau(:,b) = max(tau(:,b),hypot(Rec.txz(act,k),Rec.tyz(act,k))); end
    end
end
sf = failSandwich(R,L,Rec.sgx(act,:),Rec.sgy(act,:),tau,press);
xa = Rec.xc(act); ya = Rec.yc(act); sf.x = xa(sf.at); sf.y = ya(sf.at);
end
