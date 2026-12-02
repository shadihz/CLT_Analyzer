function NM = plateHygroNM(p,R)
% PLATEHYGRONM  hygrothermal resultants on the plate when "add hygrothermal load" is on and the environment is on (old GUI hygroNM).
% Module: gui (private)  |  used by: modelPlateInput, modelPlateSolve, plateSig
NM = zeros(6,1);
if p.hygro && R.H.on, NM = R.ABD*[R.eps0h; R.kaph]; end
end
