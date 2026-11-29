function shellWorkflow(fig,root)
% SHELLWORKFLOW  left column of the workflow GUI: the four step buttons and the laminate summary box.
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(root,[7 1]); g.Layout.Row = 1; g.Layout.Column = 1; g.Padding = [10 12 10 12]; g.RowSpacing = 6;
g.RowHeight = {'fit',36,36,36,36,'fit','1x'}; g.BackgroundColor = [1 1 1];
uilabel(g,'Text','WORKFLOW','FontWeight','bold','FontColor',[0.35 0.38 0.44]);
nm = {'1  Material & layup','2  Loads & environment','3  Analysis','4  Results'};
for k = 1:4
    uibutton(g,'Text',nm{k},'Tag',sprintf('v3Step%d',k),'HorizontalAlignment','left','ButtonPushedFcn',guarded(fig,@() goStep(fig,k)));
end
p = uipanel(g,'Title','LAMINATE','FontWeight','bold');
gs = uigridlayout(p,[1 1]); gs.Padding = [6 6 6 6];
uilabel(gs,'Text','','Tag','v3Summary','WordWrap','on','VerticalAlignment','top');
end
