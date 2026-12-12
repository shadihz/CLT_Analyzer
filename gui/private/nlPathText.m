function [label,lines] = nlPathText(nl)
% NLPATHTEXT  path of a large-deflection result Res.nl for the status line and the plate text (roadmap X91 stage B): label =
% 'N load steps' (load control, as before) or 'arc length: N steps, maximum load factor x at step k, the full load was NOT reached
% (results at load factor y, step N)'; lines = {} or the report line of the arc-length path.
% Module: gui (private)  |  used by: plateStatus, ptLarge
label = sprintf('%d load steps',nl.steps); lines = {};
if ~isfield(nl,'path') || ~strcmp(nl.path,'arc'), return; end
s = sprintf('%d steps',nl.steps);
if ~isempty(nl.limit), s = [s sprintf(', maximum load factor %.3f at step %d',nl.limit)]; end
if ~nl.full, s = [s sprintf(', the full load was NOT reached (results at load factor %.3f, step %d)',nl.lambda(end),nl.steps)]; end
label = ['arc length: ' s]; lines = {['    arc-length path (roadmap X91): ' s '.']};
end
