function loDrawMap(ax,r)
% LODRAWMAP  the Phi-Psi map of a double-double layup optimisation (roadmap X33): every DD of the grid coloured by its worst
% first-ply ratio at 4 plies (strongest) or by the plies it needs (thinnest), the best design ringed.
% Module: gui (private)  |  used by: loResults
v = r.map(:,r.mapVal); nm = ternary(r.mapVal == 3,'first-ply ratio at 4 plies','plies needed');
scatter(ax,r.map(:,1),r.map(:,2),30,v,'filled'); hold(ax,'on');
b = r.full(1,[1 3]); plot(ax,b(1),b(2),'ko','MarkerSize',12,'LineWidth',2); hold(ax,'off');
colorbar(ax); axis(ax,[0 90 0 90]); xlabel(ax,'\Phi [deg]'); ylabel(ax,'\Psi [deg]'); title(ax,sprintf('%s (%s)',r.plot.title,nm));
end
