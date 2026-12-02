function m = libRemove(m,nm,scope)
% LIBREMOVE  remove material nm from the project; refused for a material used by a layer and for the last material.
% Module: gui (private)  |  used by: libAction
k = find(strcmp(m.mats(:,1),nm),1);
if ~strcmp(scope,'project') || isempty(k), error('Select a project material (In project) to remove.'); end
if any(strcmp(m.layers(:,1),nm)), error('Material %s is used by one or more layers: change those layers first.',nm); end
if size(m.mats,1) < 2, error('At least one material is required.'); end
m.mats(k,:) = []; m.matHyg(strcmp(m.matHyg.name,nm),:) = [];
end
