function plvView(fig)
% PLVVIEW  the field-map controls from the view state; the ply list follows the laminate, the mode list the last eigen analysis.
% Module: gui (private)  |  used by: plateResultsView
s = plvState(fig); m = getappdata(fig,'model'); tg = @(t) findall(fig,'Tag',t);
if isempty(tg('v3PlField')), return; end
n = 0; if ~isempty(m.res.L), n = numel(m.res.L.t); end
dd = tg('v3PlPly'); dd.ItemsData = []; dd.Items = [{'Critical ply (per element)'} arrayfun(@(k) sprintf('Layer %d',k),1:n,'UniformOutput',false)]; dd.ItemsData = 0:n;
s.ply = min(s.ply,n); pr = m.res.plate; e = tg('v3PlEig'); e.ItemsData = [];
if ~isempty(pr) && ~isempty(pr.eig), e.Items = pr.eig.titles; e.ItemsData = 1:numel(pr.eig.titles); s.eig = min(s.eig,numel(pr.eig.titles));
else, e.Items = {'(run Natural frequencies or Buckling first)'}; e.ItemsData = 1; s.eig = 1;
end
setappdata(fig,'plView',s); F = guiFields('view');
for k = 1:size(F,1), v = modelField(s,F{k,2}); if isnumeric(v) && isscalar(v) && isnan(v), v = []; end, set(tg(F{k,1}),'Value',v); end
end
