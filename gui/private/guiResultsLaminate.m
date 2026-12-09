function guiResultsLaminate(fig,parent)
% GUIRESULTSLAMINATE  step 4 Results > Laminate: a page list (ply strains & stresses, failure, stiffness vs direction,
% environment effects, layup & fibre directions, report, free edge; plate: report, mode table, transient w(t), convergence, field maps; studies; layup optimisation) and one page per entry.
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(parent,[2 2]); g.RowHeight = {'fit','1x'}; g.ColumnWidth = {200,'1x'}; g.Padding = [0 0 0 0];
uilabel(g,'Text','LAMINATE / PLATE','FontWeight','bold','FontColor',[0.35 0.38 0.44]);
t = uilabel(g,'Text','4 Results','FontSize',18,'FontWeight','bold'); t.Layout.Column = 2;
names = {'Ply strains & stresses','Failure (all criteria)','Stiffness vs direction','Environment effects','Layup & fibre directions','Report','Free edge','Plate: report','Plate: mode table','Plate: transient w(t)','Plate: convergence','Plate: field maps','Studies','Layup optimisation'};
host = uigridlayout(g,[1 1]); host.Layout.Row = 2; host.Layout.Column = 2; host.Padding = [0 0 0 0];
pg = gobjects(1,14);
for k = 1:14, pg(k) = uipanel(host,'BorderType','none','Visible',ternary(k == 1,'on','off'),'Tag',sprintf('v3Res%d',k)); pg(k).Layout.Row = 1; pg(k).Layout.Column = 1; end
lb = uilistbox(g,'Items',names,'ItemsData',1:14,'Value',1,'Tag','v3ResPages'); lb.Layout.Row = 2; lb.Layout.Column = 1;
lb.ValueChangedFcn = guarded(fig,@() resultsShow(fig));
resultsPages(fig,pg);
end
