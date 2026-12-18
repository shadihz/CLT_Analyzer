function in = modelExportOld(m)
% MODELEXPORTOLD  the inputs of a workflow-GUI model in the old model-file format (pure; inverse of modelImportOld): the fields, their
% order and their types as the old GUI's collectModel writes them, so the same inputs give the same input hash (modelHash) in both
% GUIs. The per-material k3 / D3 / Mm become the old comma lists (one value per material row; '' unless given for every material).
% Module: gui (public)  |  used by: fileSave, validation
e = m.env; F = m.fail; p = m.plate; h = @(k) hygList(m.matHyg,m.mats(:,1),k);
in.materials = m.mats; in.layers = m.layers; in.loads = m.loads(:)';
in.env = struct('on',logical(e.on),'T',e.T,'Tsf',e.Tsf,'Mc',e.Mc,'degrade',logical(e.degrade),'insitu',logical(e.insitu),'dTz',e.dTz,'k3',h('k3'), ...
    'moist',e.moist,'RH',e.RH,'days',e.days,'faces',e.faces,'D3',h('D3'),'Mm',h('Mm'));
in.fe = m.fe; in.study = m.study; in.lo = loExportNew(m.lo); in.matStats = table2struct(m.matStats); in.trans = p.trans;   % lo: X32b / X34 settings only when used
in.fail = struct('crit',F.crit,'f12',F.f12,'mechOn',F.mech.on,'mechCrit',F.mech.crit,'phi0',F.mech.phi0,'d',F.mech.d,'ifss',F.mech.ifss, ...
    'vf',F.mech.vf,'le',F.mech.le,'geo',F.mech.geo,'zl',F.mech.zl,'eta',F.mech.eta,'nlShear',logical(m.nlShear));
f = {'a','b','nx','ny','p','notched','contact','eqShear','hygro','stab','gx','gy','gr','map','quad','tri','outline','mesh','target','theory','order'};
for k = 1:numel(f), in.plate.(f{k}) = p.(f{k}); end
if any(p.rigidDisp), in.plate.rigidDisp = p.rigidDisp; end   % rigid edge motion (X96): only when used, older files stay as they were
if any(p.railArm), in.plate.railArm = p.railArm; end         % rigid rail pin (X98), likewise
in.constraints = p.constraints; in.pointLoads = p.pointLoads; in.distLoads = p.distLoads; in.cutouts = p.cutouts;
if ~isempty(p.zones), in.zones = p.zones; end                 % laminate zones (X33) only when used: old inputs and their hash stay
if p.grav(1), in.plate.grav = p.grav; end                    % self-weight (X105), likewise
if ~isempty(p.masses), in.masses = p.masses; end              % point masses and mass patches (X105), likewise
in.view = m.view;
end
