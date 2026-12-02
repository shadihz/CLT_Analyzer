function lim = plvLimits(f,v,pr,L,cs)
% PLVLIMITS  colour / height limits of field f for the colour-scale choice cs (old GUI fieldLimits: plateColorLimits); never empty.
% Module: gui (private)  |  used by: plvMap, plvTrue, plvHeight, plvSolidField
info = plateFieldInfo(f); nmax = max(1,numel(L.t)); if f == 27, nmax = 7; end
lim = plateColorLimits(v(:),info.kind,cs,plateGroupRef(f,pr.Res,pr.Rec),nmax);
if ~(lim(2) > lim(1)), lim = lim(1) + [-1 1]; end
end
