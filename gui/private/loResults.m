function loResults(fig)
% LORESULTS  Results > Layup optimisation from m.res.lo: the best stack and the designs table (empty without a valid optimisation).
% Module: gui (private)  |  used by: loRun, resultsView, plateChanged
ax = findall(fig,'Tag','v3OpAx'); t = findall(fig,'Tag','v3OpTab');
if isempty(ax), return; end
r = getappdata(fig,'model').res.lo; cla(ax);
if isempty(r) || ~r.ok, t.Data = {}; title(ax,'Run the layup optimisation (Analysis > Layup optimisation)'); return; end
loDraw(ax,r.plot); t.Data = r.data;
end
