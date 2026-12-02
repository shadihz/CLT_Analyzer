function lamFreeEdgeDraw(fig)
% LAMFREEEDGEDRAW  plot and text of the free-edge page at the chosen interface (from m.res.fe); the report page gets the text too.
% Module: gui (private)  |  used by: lamFreeEdge, resultsPages (interface list)
m = getappdata(fig,'model'); r = m.res;
if ~isfield(r,'fe'), return; end
k = get(findall(fig,'Tag','v3FeIf'),'Value'); F = r.fe.F; h = r.R.h; d = (F.b - F.y)/h; w = d <= 2;     % two laminate thicknesses from y = +b
ax = findall(fig,'Tag','v3FeAx'); cla(ax); hold(ax,'on');
plot(ax,d(w),F.sz(w,k),'-','LineWidth',1.6,'DisplayName','\sigma_z'); plot(ax,d(w),F.txz(w,k),'-','LineWidth',1.6,'DisplayName','\tau_{xz}');
plot(ax,d(w),F.tyz(w,k),'-','LineWidth',1.6,'DisplayName','\tau_{yz}'); xline(ax,F.h0/h,'k:','averaging length','HandleVisibility','off');
xlabel(ax,'distance from the free edge / laminate thickness'); ylabel(ax,'stress [MPa]'); legend(ax,'Location','northeast'); grid(ax,'on'); box(ax,'on'); hold(ax,'off');
title(ax,sprintf('Interface %d (plies %d/%d): interlaminar stresses near the free edge',k,k,k + 1));
txt = [lamFreeEdgeText(F,r.fe.Ft,r,k,d); {''}; feOnsetText(r.fe.O)];
set(findall(fig,'Tag','v3FeTxt'),'Value',txt);
set(findall(fig,'Tag','v3Report'),'Value',[r.report; {''}; txt]);
end
