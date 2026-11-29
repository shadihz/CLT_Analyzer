function txt = modelReport(m,R,L,M)
% MODELREPORT  laminate report lines of a GUI model and its analysis (buildReport with the source of each imported material and,
% when nonlinear shear is on, the Ramberg-Osgood laws; as the old GUI's analyze).
% Module: gui (public)  |  used by: refreshLaminate, validation
M.source = repmat({''},numel(M.name),1);
for k = 1:numel(M.name)
    s = m.matStats.source(strcmp(m.matStats.material,M.name{k}) & ~cellfun(@isempty,m.matStats.source)); if ~isempty(s), M.source{k} = s{1}; end
end
ro = [];
if m.nlShear, ro = [M.K12 M.n12]; ro(ro(:,1) <= 0,:) = NaN; end      % K = 0: linear (NaN row)
txt = splitlines(buildReport(R,L,M,ro));
end
