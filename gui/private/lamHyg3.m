function lamHyg3(fig)
% LAMHYG3  bottom-left environment plot: residual stress per ply, mechanism indices vs temperature or moisture, or the
% moisture profile / uptake of the diffusion analysis (choice v3HygView).
% Module: gui (private)  |  used by: lamEnvironment, resultsPages (plot choice)
m = getappdata(fig,'model'); r = m.res; if isempty(r.R), return; end
ax = findall(fig,'Tag','v3Hyg3'); v = get(findall(fig,'Tag','v3HygView'),'Value'); cla(ax); hold(ax,'on');
if v >= 4, lamMoisture(ax,r.H,v); return; end
if v == 1, lamResidual(ax,r.R,r.H,numel(r.L.t)); return; end
ids = [1 2 3 4 5 7]; ids = ids(r.F.mech.on(ids));
if isempty(ids)
    text(ax,0.5,0.5,'Switch on at least one failure mechanism (failure settings)','Units','normalized','HorizontalAlignment','center');
    ax.XTick = []; ax.YTick = []; title(ax,'Failure mechanism indices'); box(ax,'on'); hold(ax,'off'); return
end
ax.XTickMode = 'auto'; ax.YTickMode = 'auto';
[xs,idx] = lamMechSweep(r,v);
lamMechPlot(ax,r.H,xs,idx,ids,v);
end
