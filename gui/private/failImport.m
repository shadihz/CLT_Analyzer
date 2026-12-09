function m = failImport(m,in)
% FAILIMPORT  the failure settings of an old model file into m.fail (criterion, F12*, mechanisms and their parameters) and its
% nonlinear-shear switch into m.nlShear (old models: linear shear; old GUI apFail).
% Module: gui (private)  |  used by: modelImportOld
f = in.fail; F = m.fail;
F.crit = f.crit; F.f12 = f.f12;
F.mech = struct('on',logical(f.mechOn(:)'),'crit',double(f.mechCrit(:)'),'phi0',f.phi0,'d',f.d,'ifss',f.ifss,'vf',f.vf,'le',f.le, ...
    'geo',logical(f.geo),'zl',f.zl,'eta',f.eta);
m.fail = F; m.nlShear = isfield(f,'nlShear') && logical(f.nlShear);
end
