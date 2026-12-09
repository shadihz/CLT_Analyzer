function resultsPages(fig,pg)
% RESULTSPAGES  the controls of the six Results > Laminate pages pg (tables, axes, view choices; all found by Tag).
% Module: gui (private)  |  used by: guiResultsLaminate
g = uigridlayout(pg(1),[2 2]); g.RowHeight = {'1x','1x'};
t = uitable(g,'Tag','v3StressTab','ColumnName',{'Layer','theta [deg]','Surface','z [mm]','eps_x','eps_y','gam_xy', ...
    'sig_x [MPa]','sig_y [MPa]','tau_xy [MPa]','sig_1 [MPa]','sig_2 [MPa]','tau_12 [MPa]'}); t.Layout.Row = 1; t.Layout.Column = [1 2];
newAxes(g,'v3StressG',2,1); newAxes(g,'v3StressM',2,2);
g = uigridlayout(pg(2),[5 2]); g.RowHeight = {28,'fit','0.7x','0.55x','1.2x'};
c = uigridlayout(g,[1 2]); c.Layout.Column = [1 2]; c.ColumnWidth = {'fit','1x'}; c.Padding = [0 0 0 0];
uilabel(c,'Text','Envelope view:');
uidropdown(c,'Tag','v3EnvView','Items',{'All criteria (stacked strokes)','Selected criterion only','Difference to the selected criterion [%]', ...
    'All criteria, zoomed to the selected one'},'ItemsData',1:4,'ValueChangedFcn',guarded(fig,@() lamEnvelope(fig)));
n = uilabel(g,'Tag','v3EnvNote','Text','','FontAngle','italic','WordWrap','on'); n.Layout.Column = [1 2];
t = uitable(g,'Tag','v3FailTab','ColumnName',{'Layer','theta [deg]','FI MaxStress','SR MaxStress','FI MaxStrain','SR MaxStrain','FI Tsai-Hill', ...
    'SR Tsai-Hill','FI Tsai-Wu','SR Tsai-Wu','FI Hashin','SR Hashin','FI Mechanism','SR Mechanism','FI Puck','SR Puck', ...
    'Critical mode (selected criterion)','Status (selected)'}); t.Layout.Row = 3; t.Layout.Column = [1 2];
t = uitable(g,'Tag','v3MechTab','ColumnName',{'Layer','theta [deg]','Fibre tension','Fibre kinking/compr.','Matrix tension', ...
    'Matrix compr.','In-plane shear','Fibre pull-out','Governing mechanism'}); t.Layout.Row = 4; t.Layout.Column = [1 2];
newAxes(g,'v3FailBar',5,1); newAxes(g,'v3FailEnv',5,2);
g = uigridlayout(pg(3),[2 2]); g.ColumnWidth = {'1x',300};
newAxes(g,'v3StiffLine',1,[1 2]); newAxes(g,'v3StiffPolar',2,1);
t = uitable(g,'Tag','v3StiffTab','ColumnName',{'Property','Value'},'ColumnWidth',{170,'auto'}); t.Layout.Row = 2; t.Layout.Column = 2;
g = uigridlayout(pg(4),[4 2]); g.RowHeight = {28,'fit','1x','1x'};
c = uigridlayout(g,[1 2]); c.Layout.Column = [1 2]; c.ColumnWidth = {'fit','1x'}; c.Padding = [0 0 0 0];
uilabel(c,'Text','Bottom-left plot:');
uidropdown(c,'Tag','v3HygView','Items',{'Residual hygrothermal stress per ply','Failure mechanism indices vs temperature (applied load)', ...
    'Failure mechanism indices vs moisture (applied load)','Moisture profile through the thickness (diffusion)','Moisture uptake over time (diffusion)'}, ...
    'ItemsData',1:5,'ValueChangedFcn',guarded(fig,@() lamHyg3(fig)));
n = uilabel(g,'Text','Mechanism indices use the failure mechanisms of the failure settings; delamination is evaluated in the plate analysis only.', ...
    'FontAngle','italic','WordWrap','on'); n.Layout.Column = [1 2];
newAxes(g,'v3Hyg1',3,1); newAxes(g,'v3Hyg2',3,2); newAxes(g,'v3Hyg3',4,1); newAxes(g,'v3Hyg4',4,2);
g = uigridlayout(pg(5),[3 2]); g.RowHeight = {28,'1x','1x'}; g.ColumnWidth = {'1.5x','1x'};
c = uigridlayout(g,[1 2]); c.Layout.Column = [1 2]; c.ColumnWidth = {'fit','1x'}; c.Padding = [0 0 0 0];
uilabel(c,'Text','Highlight layer:'); uidropdown(c,'Tag','v3LaySel','Items',{'All layers'},'ItemsData',0,'ValueChangedFcn',guarded(fig,@() lamLayupViews(fig)));
newAxes(g,'v3Lay3D',[2 3],1); newAxes(g,'v3LayStack',2,2); newAxes(g,'v3LayTop',3,2);
g = uigridlayout(pg(6),[1 1]);
uitextarea(g,'Tag','v3Report','Editable','off','FontName','Courier New','FontSize',12);
g = uigridlayout(pg(7),[3 1]); g.RowHeight = {28,'1x',190};
c = uigridlayout(g,[1 2]); c.ColumnWidth = {'fit','1x'}; c.Padding = [0 0 0 0];
uilabel(c,'Text','Interface:');
uidropdown(c,'Tag','v3FeIf','Items',{'(open this page)'},'ItemsData',0,'ValueChangedFcn',guarded(fig,@() lamFreeEdgeDraw(fig)));
newAxes(g,'v3FeAx',2,1);
uitextarea(g,'Tag','v3FeTxt','Editable','off','FontName','Consolas');
g = uigridlayout(pg(8),[1 1]);
uitextarea(g,'Tag','v3PlReport','Editable','off','FontName','Courier New','FontSize',11,'Value',{'Solve the plate (Analysis > Plate).'});
g = uigridlayout(pg(9),[1 1]);
uitable(g,'Tag','v3PlEigTab','ColumnName',{'Mode','Frequency [Hz] / load factor','Description'},'ColumnWidth',{60,190,'auto'});
g = uigridlayout(pg(10),[1 1]); newAxes(g,'v3PlTrAx',1,1);
g = uigridlayout(pg(11),[1 1]);
uitable(g,'Tag','v3PlConvTab','ColumnName',{'Quantity','Mesh x1','Mesh x2','Mesh x4','Observed order','Extrapolated','Error of finest [%]','Verdict'});
plvPage(fig,pg(12));
g = uigridlayout(pg(13),[3 1]); g.RowHeight = {'fit','1x',170};
c = uigridlayout(g,[1 2]); c.ColumnWidth = {'fit','1x'}; c.Padding = [0 0 0 0];
uibutton(c,'Text','Export CSV...','Tag','v3SdExport','ButtonPushedFcn',guarded(fig,@() studyExport(fig)));
newAxes(g,'v3SdAx',2,1); t = uitable(g,'Tag','v3SdTab'); t.Layout.Row = 3;
g = uigridlayout(pg(14),[3 1]); g.RowHeight = {'1x',170,'fit'}; newAxes(g,'v3OpAx',1,1);
uitable(g,'Tag','v3OpTab','ColumnName',{'#','layup (bottom to top)','objective','buckling factor','failure factor','governs','stiffness index', ...
    'max stress','max strain','Tsai-Hill','Tsai-Wu','Hashin','critical ply (mode)','ply t for factor 1 [mm]'},'CellSelectionCallback',@(~,ev) setappdata(fig,'plSel_v3OpTab',unique(ev.Indices(:,1))'));
c = uigridlayout(g,[1 3]); c.ColumnWidth = {'fit','fit','1x'}; c.Padding = [0 0 0 0];
uibutton(c,'Text','Use this layup','Tag','v3OpUse','Tooltip','Writes the selected (or first) design into the layer table and analyses it.','ButtonPushedFcn',guarded(fig,@() loUse(fig)));
uibutton(c,'Text','Export CSV...','Tag','v3OpExport','ButtonPushedFcn',guarded(fig,@() loExport(fig)));
end
