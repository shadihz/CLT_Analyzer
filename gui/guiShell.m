function fig = guiShell()
% GUISHELL  the workflow GUI (plan W2b): menus, workflow column 1 Material & layup / 2 Loads & environment / 3 Analysis /
% 4 Results, one status line and a Next button. The model struct lives on the figure (appdata 'model'); every callback runs
% through guarded, so an error ends on the status line.
%   fig = guiShell()   opens the window with the default model (modelNew) and returns the figure.
% Module: gui (public)  |  used by: CLT_Laminate_Analyzer('v3'), validation
scr = get(groot,'ScreenSize'); wf = min(1440,round(0.96*scr(3))); hf = min(880,round(0.9*scr(4)));
fig = uifigure('Name','CLT Laminate Analyzer','Tag','v3Fig','Position',[max(1,round((scr(3)-wf)/2)) max(1,round((scr(4)-hf)/2)) wf hf]);
setappdata(fig,'model',modelNew()); setappdata(fig,'stale',true); setappdata(fig,'step',1);
shellMenus(fig);
root = uigridlayout(fig,[2 2]); root.RowHeight = {'1x',44}; root.ColumnWidth = {220,'1x'}; root.Padding = [0 0 0 0]; root.RowSpacing = 0; root.ColumnSpacing = 0;
shellWorkflow(fig,root);
host = uigridlayout(root,[1 1]); host.Layout.Row = 1; host.Layout.Column = 2; host.Padding = [12 10 12 6];
pages = gobjects(1,4);
for k = 1:4
    pages(k) = uipanel(host,'BorderType','none','Tag',sprintf('v3Page%d',k),'Visible','off'); pages(k).Layout.Row = 1; pages(k).Layout.Column = 1;
end
guiStepLayup(fig,pages(1));
shellNote(pages(2),'2 Loads & environment',['Built in slice S2 of the GUI rebuild. Until then the analysis uses the loads and the environment ' ...
    'of the loaded example (File > Load example); the laminate results are under 4 Results.']);
shellNote(pages(3),'3 Analysis',['The laminate analysis runs as you type (no Analyze button). Its options (failure criterion, mechanisms, ' ...
    'free edge) come in slice S3; plate, studies and layup optimisation in S4-S6. Press Run to see the laminate results.']);
guiResultsLaminate(fig,pages(4));
bar = uigridlayout(root,[1 2]); bar.Layout.Row = 2; bar.Layout.Column = [1 2]; bar.ColumnWidth = {'1x',170}; bar.Padding = [12 6 12 6];
st = uilabel(bar,'Text','Ready','Tag','v3Status','WordWrap','on'); setappdata(fig,'statusLabel',st);
uibutton(bar,'Text','Next','Tag','v3Next','FontWeight','bold','ButtonPushedFcn',guarded(fig,@() goStep(fig,mod(getappdata(fig,'step'),4) + 1)));
goStep(fig,1);
guardRun(fig,@() refreshLaminate(fig),{});
scaleText(fig,ternary(scr(4) < 800,0.85,1));
end
