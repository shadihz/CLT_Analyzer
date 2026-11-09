function Rec = delamIndex(Rec,R,L,F)
% Module: plate (private)  |  used by: plateRecover
% delamination index FIdel at the interfaces (stress criteria or the energy index with Benzeggagh-Kenane mixed-mode toughness) and
% the interface energy release rate estimate GI, GII (N/mm; x1e3 = J/m^2): strain energy of a process zone of length lz loaded by
% the interlaminar stresses, G_I = sz+^2*lz/(2*E3), G_II = tau^2*lz/(2*G13); delMax, delIf = largest index and its interface
n = numel(L.t);
Zt = zeros(1,n-1); Il = Zt;
for k = 1:n-1
    Zt(k) = min(R.Me.Zt(L.mat(k)),R.Me.Zt(L.mat(k+1)));
    Il(k) = min(R.Me.ILSS(L.mat(k)),R.Me.ILSS(L.mat(k+1)));
end
sp = max(Rec.sz,0); tt = hypot(Rec.txz,Rec.tyz);
GIcv = zeros(1,n-1); GIIcv = GIcv; E3v = GIcv; G13v = GIcv; lz = GIcv;
for k = 1:n-1
    a1 = L.mat(k); a2 = L.mat(k+1);
    GIcv(k) = min(R.Me.GIc(a1),R.Me.GIc(a2)); GIIcv(k) = min(R.Me.GIIc(a1),R.Me.GIIc(a2));
    E3v(k) = min(R.Me.E2(a1),R.Me.E2(a2))*1e3; G13v(k) = min(R.Me.G13(a1),R.Me.G13(a2))*1e3;
    lz(k) = F.mech.zl; if lz(k) <= 0, lz(k) = min(R.z(k+1)-R.z(k),R.z(k+2)-R.z(k+1)); end
end
Rec.GI = sp.^2.*lz./(2*E3v); Rec.GII = tt.^2.*lz./(2*G13v);
Gt = Rec.GI + Rec.GII; xm = Rec.GII./max(Gt,realmin);
Gc = GIcv + (GIIcv - GIcv).*xm.^F.mech.eta;                 % Benzeggagh-Kenane mixed-mode toughness
switch F.mech.crit(6)
    case 1, Rec.FIdel = sqrt((sp./Zt).^2 + (tt./Il).^2);
    case 2, Rec.FIdel = max(sp./Zt,tt./Il);
    case 3, Rec.FIdel = sp./Zt + tt./Il;
    otherwise, Rec.FIdel = sqrt(Gt./Gc);                    % linearised energy index (FI = 1/SR)
end
[Rec.delMax,Rec.delIf] = max(Rec.FIdel,[],2);
end
