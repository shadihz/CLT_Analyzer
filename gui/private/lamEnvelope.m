function lamEnvelope(fig)
% LAMENVELOPE  first-ply failure envelopes of the seven criteria; views: 1 all (stacked strokes), 2 selected only,
% 3 % difference to the selected one, 4 all zoomed to the selected one. The note names criteria whose curves coincide.
% Module: gui (private)  |  used by: resultsView, resultsPages (view choice)
env = getappdata(fig,'envs'); m = getappdata(fig,'model'); r = m.res; if isempty(env) || isempty(r.R), return; end
ax = findall(fig,'Tag','v3FailEnv'); v = get(findall(fig,'Tag','v3EnvView'),'Value'); c = r.F.crit;
names = r.R.fail.names; cols = lines(7); styles = {'-','--',':','-.','-','--',':'}; mk = {'o','s','^','d','v','p','h'};
rad = cell2mat(cellfun(@(e) e.rad(:)',env(:),'UniformOutput',false));
lbl = coincidenceLabels(rad,names); notes = lbl(~strcmp(lbl,names));
set(findall(fig,'Tag','v3EnvNote'),'Text',ternary(isempty(notes),'No two criteria coincide.',['Overlapping curves: ' strjoin(notes,'   |   ')]));
cla(ax); hold(ax,'on');
if v == 3, lamEnvDiff(ax,env,c,names,cols,styles); return; end
order = [setdiff(1:7,c), c]; if v == 2, order = c; end
w = linspace(6,1.5,numel(order));
for q = 1:numel(order)
    e = env{order(q)}; cc = order(q); ind = 1:10:numel(e.X);
    plot(ax,e.X,e.Y,styles{cc},'Color',cols(cc,:),'LineWidth',w(q),'DisplayName',names{cc});
    plot(ax,e.X(ind),e.Y(ind),mk{cc},'Color',cols(cc,:),'MarkerSize',5,'HandleVisibility','off');
end
lamApplied(ax,r.R);
if v == 4
    e = env{c}; rx = [min(e.X) max(e.X)]; ry = [min(e.Y) max(e.Y)];
    xlim(ax,rx + [-1 1]*max(0.15*diff(rx),1)); ylim(ax,ry + [-1 1]*max(0.15*diff(ry),1));
end
styleLegend(ax,3); xlabel(ax,'Nx at first-ply failure [N/mm]'); ylabel(ax,'Ny at first-ply failure [N/mm]');
title(ax,'First-ply failure envelope (Nxy = M = 0)'); hold(ax,'off');
end
