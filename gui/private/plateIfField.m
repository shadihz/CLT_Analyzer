function v = plateIfField(Rec,code,E)
% PLATEIFFIELD  interlaminar field at the interface with the largest delamination index: txz, tyz, sz (codes 24-26), energy release
% rate G [J/m2] (28) or mode-II share (29) (old GUI elemInterface, elemEnergy).
% Module: gui (private)  |  used by: plateElemField
if code <= 26, src = Rec.txz; else, src = Rec.GI; end
if isempty(src), v = zeros(E,1); return; end
lin = sub2ind(size(src),(1:E)',Rec.delIf);
switch code
    case {24,25,26}, arr = {Rec.txz,Rec.tyz,Rec.sz}; a = arr{code-23};
    case 28,         a = 1e3*(Rec.GI + Rec.GII);
    otherwise,       a = Rec.GII./max(Rec.GI + Rec.GII,realmin);
end
v = a(lin);
end
