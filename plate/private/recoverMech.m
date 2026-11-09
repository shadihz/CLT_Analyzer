function Rec = recoverMech(Rec,F,MG,rowmax,n)
% Module: plate (private)  |  used by: plateRecover
% governing mechanism of the mechanism-based criterion (crit 6); delamination (mechanism 6) governs where its index is larger
E = numel(Rec.FImax); Rec.mechGov = zeros(E,1);
if F.crit ~= 6, return; end
Rec.mechGov = MG(sub2ind(size(MG),(1:E)',rowmax));
if F.mech.on(6) && n > 1
    dom = Rec.delMax > Rec.FImax;
    Rec.FImax(dom) = Rec.delMax(dom); Rec.mechGov(dom) = 6;
    Rec.SRmin = min(Rec.SRmin,1./max(Rec.delMax,eps));
end
end
