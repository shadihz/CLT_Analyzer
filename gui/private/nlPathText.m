function [label,lines] = nlPathText(nl)
% NLPATHTEXT  path of a large-deflection result Res.nl for the status line and the plate text (roadmap X91 stage B): label =
% 'N load steps' (load control, as before) or 'arc length: N steps, maximum load factor x at step k, the full load was NOT reached
% (results at load factor y, step N)', plus the critical points of nlCritText (X102); lines = the report lines of the arc-length path
% and the critical points ({} without them).
% Module: gui (private)  |  used by: plateStatus, ptLarge
arc = isfield(nl,'path') && strcmp(nl.path,'arc'); label = sprintf('%d load steps',nl.steps); [cl,lines] = nlCritText(nl,arc);
if ~arc, label = [label cl]; return; end
s = sprintf('%d steps',nl.steps);
if ~isempty(nl.limit), s = [s sprintf(', maximum load factor %.3f at step %d',nl.limit)]; end
if ~nl.full, s = [s sprintf(', the full load was NOT reached (results at load factor %.3f, step %d)',nl.lambda(end),nl.steps)]; end
label = ['arc length: ' s cl]; lines = [{['    arc-length path (roadmap X91): ' s '.']} lines];
end
