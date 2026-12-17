function m = plateKeep(m,old)
% PLATEKEEP  after a laminate analysis: keep the plate result of the old results old when the plate stiffness is unchanged
% (signature), with stresses, failure indices and the first-ply load recomputed; natural frequencies only while the inertia is
% unchanged too (old GUI plateAfterAnalysis). The last convergence study is kept (it counts only for an equal plate input).
% Module: gui (private)  |  used by: refreshLaminate
m.res.plateCv = old.plateCv; pr = old.plate; m.res.plate = [];
if isempty(pr) || strcmp(pr.kind,'convergence') || (isfield(pr.P,'zones') && ~isempty(pr.P.zones)), return; end   % zones (X33): solve again
r = m.res; p = m.plate; NM = plateHygroNM(p,r.R);
sg = plateSig(m,struct('ABD',r.R.ABD,'NM',NM,'As',shearStiffness(r.R,r.L,plateShearK(p),plateSpan(plateGeometry(p)))));
if strcmp(pr.kind,'modal')
    if isequal(sg,pr.sig) && isequal(plateInertia(r.R,r.L,r.M),pr.eig.I), m.res.plate = pr; end
    return
end
if ~isequal(sg,pr.Res.sig), return; end
pr.Rec = plateRecover(pr.Res,r.R,r.L,r.F,NM);
if ~strcmp(pr.kind,'buckle'), pr.ff = plateFailureLoad(pr.Res,pr.Rec,r.R,r.L,r.F,NM); end
m.res.plate = pr;
end
