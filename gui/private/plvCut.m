function c = plvCut(m,s)
% PLVCUT  section cut of the 3-D views as [axis value] ([] = none); the position starts at the middle of the plate (V2).
% Module: gui (private)  |  used by: plvTrue, plvHeight, plvSolid
c = [];
if s.cut > 1, L = [m.plate.a m.plate.b]; v = s.cutAt; if isempty(v) || isnan(v), v = L(s.cut - 1)/2; end, c = [s.cut - 1, v]; end
end
