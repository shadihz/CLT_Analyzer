function lamFailBar(ax,R,n)
% LAMFAILBAR  failure index per ply for every criterion (bars), FI = 1 line.
% Module: gui (private)  |  used by: resultsView
Fa = R.fail; cla(ax); hold(ax,'on');
barSafe(ax,Fa.plyFI);
h1 = yline(ax,1,'r-','FI = 1','LabelHorizontalAlignment','left','LabelVerticalAlignment','bottom'); h1.HandleVisibility = 'off';
ax.XTick = 1:n; ylim(ax,anchoredLimits(Fa.plyFI,1.2));
legend(ax,Fa.names); styleLegend(ax,3);
xlabel(ax,'Layer'); ylabel(ax,'Failure index FI'); title(ax,'Failure index per ply (FI >= 1: failed)'); grid(ax,'on'); box(ax,'on');
hold(ax,'off');
end
