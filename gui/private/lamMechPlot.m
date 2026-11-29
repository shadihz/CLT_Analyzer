function lamMechPlot(ax,H,xs,idx,ids,v)
% LAMMECHPLOT  mechanism index curves, governing maximum, FI = 1 and the current state over a T (v = 2) or M (v = 3) sweep.
% Module: gui (private)  |  used by: lamHyg3
mn = mechNames(); cols = lines(7);
for q = ids, plot(ax,xs,idx(:,q),'-o','Color',cols(q,:),'LineWidth',1.6,'MarkerSize',4,'DisplayName',mn{q}); end
plot(ax,xs,max(idx(:,ids),[],2),'k--','LineWidth',1.8,'DisplayName','governing (max)');
h1 = yline(ax,1,'r-','FI = 1','LabelHorizontalAlignment','left','LabelVerticalAlignment','bottom'); h1.HandleVisibility = 'off';
if H.on, hx = xline(ax,ternary(v == 2,H.T,H.Mc),'k:','current'); hx.HandleVisibility = 'off'; end
ylim(ax,anchoredLimits(idx(:,ids),1.2)); grid(ax,'on'); box(ax,'on'); styleLegend(ax,3);
if v == 2
    xlabel(ax,sprintf('Temperature [C]   (moisture %.2g %%, applied load)',H.Mc)); title(ax,'Mechanism indices vs temperature');
else
    xlabel(ax,sprintf('Moisture content [%% mass]   (T = %g C, applied load)',H.T)); title(ax,'Mechanism indices vs moisture');
end
ylabel(ax,'Failure index (linearised)'); hold(ax,'off');
end
