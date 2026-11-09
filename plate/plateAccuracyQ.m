function acc = plateAccuracyQ(P,Res,h,lin,cv,locs)
% PLATEACCURACYQ  accuracy report of a static result on the mapped hole mesh (roadmap B3, accuracy policy).
%   acc = plateAccuracyQ(P,Res,h,lin,cv,locs)  arguments as plateAccuracy; cv = plateHoleConvergence output for THIS model or [].
%   acc.lines text (cell array), acc.near logical per row of locs (the maximum lies within 3 local element sizes of the hole edge or a
%   clamped edge). Model-form lines are the same as in plateAccuracy.
% Module: plate (public)  |  used by: <GUI>
%   Steps (plate/private): aqHole, accuracyModelForm, aqMesh, accuracyConvergence, aqFeature, aqPoints, aqClamps, aqSupports, aqNear.
if nargin < 6, locs = cell(0,3); end
m = Res.mesh; [hole,isNotch] = aqHole(Res);
sl = 0; if isfield(Res,'nl'), we = mean(Res.w(m.quads),2); sl = max(hypot(m.Gq.x*we,m.Gq.y*we)); end
L = aqMesh(accuracyModelForm(Res,P,h,lin,sl),m,hole,isNotch);
L = accuracyConvergence(L,cv);                                  % convergence-study estimates (shared with the other accuracy report)
clampSeg = aqClamps(P);
L = aqSupports(aqPoints(aqFeature(L,Res,hole,isNotch),P),P,clampSeg);
[L,acc.near] = aqNear(L,locs,m,hole,isNotch,clampSeg);
acc.lines = L; acc.sing = [];
end
