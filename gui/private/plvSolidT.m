function [td,cf,ex] = plvSolidT(td,isCore,ex,L)
% PLVSOLIDT  drawn ply thicknesses td, core factor cf and thickness factor ex of the real-thickness view: auto (ex = 0) draws a
% sandwich core as thick as the faces together and the whole thickness as 5 % of the plate size L (old GUI solidThickness).
% Module: gui (private)  |  used by: plvSolid
cf = 1;
if ex == 0 && any(isCore), cf = min(1,sum(td(~isCore))/sum(td(isCore))); td(isCore) = cf*td(isCore); end
if ex == 0, ex = max(1,0.05*L/sum(td)); end
end
