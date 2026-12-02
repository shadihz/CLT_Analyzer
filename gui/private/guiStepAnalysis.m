function guiStepAnalysis(fig,parent)
% GUISTEPANALYSIS  step 3 Analysis: a list of the analyses (Laminate options, Plate, Studies, Optimise) and one panel per entry
% (design board 3). Studies and layup optimisation come in slices S5, S6.
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(parent,[3 2]); g.RowHeight = {'fit','fit','1x'}; g.ColumnWidth = {170,'1x'}; g.Padding = [0 0 0 0];
t = uilabel(g,'Text','3 Analysis','FontSize',18,'FontWeight','bold'); t.Layout.Column = [1 2];
t = uilabel(g,'Text','The laminate analysis runs as you type; the plate is solved with its Solve buttons. Results: step 4.','FontColor',[0.35 0.38 0.44]); t.Layout.Column = [1 2];
lb = uilistbox(g,'Tag','v3AnaList','Items',{'Laminate options','Plate','Studies','Layup optimisation'},'ItemsData',1:4,'Value',1);
host = uigridlayout(g,[1 1]); host.Padding = [0 0 0 0];
pn = gobjects(1,4);
for k = 1:4, pn(k) = uipanel(host,'BorderType','none','Tag',sprintf('v3Ana%d',k),'Visible',ternary(k == 1,'on','off')); pn(k).Layout.Row = 1; pn(k).Layout.Column = 1; end
lb.ValueChangedFcn = @(s,~) arrayfun(@(k) set(pn(k),'Visible',ternary(k == s.Value,'on','off')),1:4);
anaLaminate(fig,pn(1));
guiPlate(fig,pn(2));
shellNote(pn(3),'Studies','Question-first studies (sweep, which inputs matter, failure with scatter, design values) come in slice S5.');
shellNote(pn(4),'Layup optimisation','The layup optimisation page comes in slice S6.');
end
