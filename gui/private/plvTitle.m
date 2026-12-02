function t = plvTitle(f,s)
% PLVTITLE  title text of field f: name and unit, for ply fields the layer (or critical ply) and the surface (old GUI fieldTitle).
% Module: gui (private)  |  used by: plvMap, plvTrue, plvHeight, plvSolidField, plvPath
c = plvFieldNames(); t = c{f}; sf = {'bottom surface','top surface'};
if f >= 12 && f <= 17, t = sprintf('%s - %s, %s',t,ternary(s.ply == 0,'critical ply',sprintf('layer %d',s.ply)),sf{s.surf}); end
end
