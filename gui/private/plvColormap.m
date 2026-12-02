function c = plvColormap(f,n)
% PLVCOLORMAP  n colours of the map of field f: jet for failure, index and count fields (18 and up, except the interface stresses
% 24-26), parula otherwise (old GUI fieldColormap).
% Module: gui (private)  |  used by: plvMap, plvTrue, plvHeight, plvSolidField
if f >= 18 && ~ismember(f,24:26), c = jet(n); else, c = parula(n); end
end
