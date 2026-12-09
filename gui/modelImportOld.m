function m = modelImportOld(m,in)
% MODELIMPORTOLD  the plate part of an old-GUI model file (m.inputs = in: in.plate, constraints, pointLoads, distLoads, cutouts,
% trans) into a workflow-GUI model; older files get the defaults of the newer inputs, as the old GUI's apPlate / apPlateMesh.
% Large deflection and the mode count are not in old files: the model keeps its own. Plan W2b S4a; the study part since S5, the lo part since S6 (S7 adds the other parts).
% Module: gui (public)  |  used by: validation (S7: File > Open)
p = m.plate; d = plateDefault(); q = in.plate;
for f = {'a','b','nx','ny','p','stab','notched','contact','theory','order','mesh','target','gx','gy','gr','map','quad','tri','outline'}
    if isfield(q,f{1}), p.(f{1}) = q.(f{1}); else, p.(f{1}) = d.(f{1}); end
end
p.hygro = logical(q.hygro); p.stab = logical(p.stab); p.eqShear = 'k';
if isfield(q,'eqShear'), p.eqShear = q.eqShear; if ~ischar(p.eqShear), p.eqShear = ternary(logical(p.eqShear),'equilibrium','k'); end, end   % older files: a logical
p.map = double(p.map); p.quad = double(p.quad); p.tri = double(p.tri);
p.constraints = in.constraints; p.pointLoads = in.pointLoads; p.distLoads = in.distLoads; p.cutouts = cell(0,6);
if isfield(in,'cutouts'), p.cutouts = in.cutouts; end
if isfield(in,'trans'), p.trans = in.trans; end
m.plate = p;
m.study = oldPart(studyDefault(),in,'study'); m.lo = oldPart(loDefault(),in,'lo');
end
