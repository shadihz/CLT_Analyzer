function p = plateImport(p,in)
% PLATEIMPORT  the plate part of an old model file (in.plate, constraints, pointLoads, distLoads, cutouts, trans) over the plate inputs
% p; older files get the defaults of the newer inputs, as the old GUI's apPlate / apPlateMesh.
% Module: gui (private)  |  used by: modelImportOld
d = plateDefault(); q = in.plate;
for f = {'a','b','nx','ny','p','stab','notched','contact','theory','order','mesh','target','gx','gy','gr','map','quad','tri','outline','rigidDisp','railArm'}
    if isfield(q,f{1}), p.(f{1}) = q.(f{1}); else, p.(f{1}) = d.(f{1}); end
end
p.hygro = logical(q.hygro); p.stab = logical(p.stab); p.eqShear = 'k';
if isfield(q,'eqShear'), p.eqShear = q.eqShear; if ~ischar(p.eqShear), p.eqShear = ternary(logical(p.eqShear),'equilibrium','k'); end, end   % older files: a logical
p.map = double(p.map); p.quad = double(p.quad); p.tri = double(p.tri);
p.constraints = in.constraints; p.pointLoads = in.pointLoads; p.distLoads = in.distLoads; p.cutouts = cell(0,6);
if isfield(in,'cutouts'), p.cutouts = in.cutouts; end
p.zones = cell(0,7); if isfield(in,'zones'), p.zones = in.zones; end   % laminate zones (X33)
p.grav = d.grav; if isfield(q,'grav'), p.grav = q.grav; end            % self-weight (X105)
p.masses = cell(0,8); if isfield(in,'masses'), p.masses = in.masses; end   % point masses and mass patches (X105)
if isfield(in,'trans'), p.trans = in.trans; end
end
