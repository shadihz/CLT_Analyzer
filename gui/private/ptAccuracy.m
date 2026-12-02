function o = ptAccuracy(c,Res,Rec,ie,id)
% PTACCURACY  accuracy report (roadmap A6) at the maximum failure and delamination indices; a convergence study of the same plate
% input counts (old GUI ptAccuracy).
% Module: gui (private)  |  used by: modelPlateText
locs = {'max failure index',Rec.xc(ie),Rec.yc(ie)};
if numel(c.L.t) > 1, locs(end+1,:) = {'max delamination index',Rec.xc(id),Rec.yc(id)}; end
if isfield(Res,'quad') && Res.quad, acc = plateAccuracyQ(c.P,Res,c.R.h,c.lin,c.cv,locs); else, acc = plateAccuracy(c.P,Res,c.R.h,c.lin,c.cv,locs); end
o = [acc.lines {''}];
end
