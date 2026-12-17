function [label,lines] = nlCritText(nl,arc)
% NLCRITTEXT  critical points of a large-deflection result Res.nl (roadmap X102 stage B) for nlPathText; arc = arc-length path.
% label = ', branch switched at load factor x (step k)' per switch, else for the first bifurcation ', bifurcation at load factor x
% (step k)' (arc-length path) or ', bifurcation passed at load factor x (step k; unstable beyond)' (load control); lines = the label as
% a report line, then one line per critical point. Empty without the bifurcation option or without critical points (the texts of
% earlier versions are unchanged).
% Module: gui (private)  |  used by: nlPathText
label = ''; lines = {};
if ~isfield(nl,'crit') || isempty(nl.crit), return; end
c = nl.crit; sw = nl.switched; b = find(c(:,3) == 2,1);
label = sprintf(', branch switched at load factor %.3f (step %d)',transpose(sw));
f = {', bifurcation passed at load factor %.3f (step %d; unstable beyond)',', bifurcation at load factor %.3f (step %d)'};
if isempty(sw) && ~isempty(b), label = sprintf(f{arc + 1},c(b,1:2)); end
ty = {'limit point','bifurcation'}; tag = {'',' (branch switched)'}; on = ismember(c(:,1),sw(:,1));
lines = arrayfun(@(k) sprintf('    critical point (roadmap X102): load factor %.4f, step %d: %s%s.',c(k,1),c(k,2),ty{c(k,3)},tag{on(k) + 1}), ...
    1:size(c,1),'UniformOutput',false);
if ~isempty(label), lines = [{['    bifurcations (roadmap X102): ' label(3:end) '.']} lines]; end
end
