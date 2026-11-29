function guiResultsLaminate(fig,parent)
% GUIRESULTSLAMINATE  step 4 Results > Laminate: a page list (ply strains & stresses, failure, stiffness vs direction,
% environment effects, layup & fibre directions, report) and one page per entry.
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(parent,[2 2]); g.RowHeight = {'fit','1x'}; g.ColumnWidth = {200,'1x'}; g.Padding = [0 0 0 0];
uilabel(g,'Text','LAMINATE','FontWeight','bold','FontColor',[0.35 0.38 0.44]);
t = uilabel(g,'Text','4 Results','FontSize',18,'FontWeight','bold'); t.Layout.Column = 2;
names = {'Ply strains & stresses','Failure (all criteria)','Stiffness vs direction','Environment effects','Layup & fibre directions','Report'};
host = uigridlayout(g,[1 1]); host.Layout.Row = 2; host.Layout.Column = 2; host.Padding = [0 0 0 0];
pg = gobjects(1,6);
for k = 1:6, pg(k) = uipanel(host,'BorderType','none','Visible',ternary(k == 1,'on','off'),'Tag',sprintf('v3Res%d',k)); pg(k).Layout.Row = 1; pg(k).Layout.Column = 1; end
lb = uilistbox(g,'Items',names,'ItemsData',1:6,'Value',1,'Tag','v3ResPages'); lb.Layout.Row = 2; lb.Layout.Column = 1;
lb.ValueChangedFcn = @(s,~) arrayfun(@(k) set(pg(k),'Visible',ternary(k == s.Value,'on','off')),1:6);
resultsPages(fig,pg);
end
