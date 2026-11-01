function sf = plateSandwich(Rec,R,L,press)
% PLATESANDWICH  sandwich failure modes of a plate result (roadmap D3): failSandwich over all elements, core shear from the interlaminar shear at the face/core interfaces.
%   sf = plateSandwich(Rec,R,L,press)  Rec = plateRecover result, press = largest surface pressure [MPa]. Removed elements (NaN) are ignored.
% Module: plate (public)  |  used by: <GUI>, validation
ic = find(R.Me.Ez(L.mat) > 0); n = numel(L.t); act = isfinite(Rec.Nx); tau = zeros(nnz(act),1);
for k = [ic(1:min(1,end)) - 1, ic(max(end,1):end)]
    if k >= 1 && k < n, tau = max(tau,hypot(Rec.txz(act,k),Rec.tyz(act,k))); end
end
sf = failSandwich(R,L,Rec.sgx(act,:),Rec.sgy(act,:),tau,press);
xa = Rec.xc(act); ya = Rec.yc(act); sf.x = xa(sf.at); sf.y = ya(sf.at);
end
