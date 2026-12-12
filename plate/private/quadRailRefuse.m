function quadRailRefuse(cons)
% Module: plate (private)  |  used by: quadConstraints
% the rigid rail (roadmap X98) needs the grid's multi-point constraints: refused on the general meshes (ROADMAP X101)
r = find(arrayfun(@(s) isfield(s,'rail') && ~isempty(s.rail),cons),1);
if ~isempty(r), error('plateSolveQ:rail','Rigid rail C%d is available on the rectangular grid only (no exact hole mesh, four-sided plate or free outline).',cons(r).row); end
end
