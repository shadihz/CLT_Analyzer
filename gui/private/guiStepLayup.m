function guiStepLayup(fig,parent)
% GUISTEPLAYUP  step 1 Material & layup: project materials as compact cards (Materials... opens the library window), laminate
% properties (update as you type) with the stack preview, and the layup table with Add / Delete / Up / Down / Mirror.
% Module: gui (private)  |  used by: guiShell
g = uigridlayout(parent,[3 3]); g.RowHeight = {'fit','fit','1x'}; g.ColumnWidth = {280,'1x',420}; g.Padding = [0 0 0 0];
t = uilabel(g,'Text','1 Material & layup','FontSize',18,'FontWeight','bold'); t.Layout.Column = [1 3];
t = uilabel(g,'Text','Pick the materials of the project, then build the stack. Row 1 is the bottom ply.','FontColor',[0.35 0.38 0.44]); t.Layout.Column = [1 3];
pM = uipanel(g,'Title','Materials in this project','FontWeight','bold'); pM.Layout.Row = 3; pM.Layout.Column = 1;
gM = uigridlayout(pM,[3 1]); gM.RowHeight = {'1x',34,'fit'};
uipanel(gM,'Tag','v3Cards','BorderType','none','Scrollable','on');
uibutton(gM,'Text','Materials...','Tag','v3MatOpen','FontWeight','bold','ButtonPushedFcn',guarded(fig,@() guiMaterialLibrary(fig)));
uilabel(gM,'Text','Adding, importing and editing materials happen in the material library window, so this window stays on the layup.','WordWrap','on','FontColor',[0.35 0.38 0.44]);
pP = uipanel(g,'Title','Laminate properties','FontWeight','bold'); pP.Layout.Row = 3; pP.Layout.Column = 2;
gP = uigridlayout(pP,[5 3]); gP.RowHeight = {'fit','fit','fit','1x','fit'};
nm = {'Ex','v3Ex';'Ey','v3Ey';'Gxy','v3Gxy';'nu_xy','v3Nu';'h','v3H';'Ex flexural','v3Exf'};
for k = 1:6
    c = uigridlayout(gP,[2 1]); c.RowHeight = {'fit','fit'}; c.Padding = [6 4 6 4]; c.RowSpacing = 0; c.BackgroundColor = [0.97 0.98 0.99];
    uilabel(c,'Text',nm{k,1},'FontColor',[0.35 0.38 0.44]); uilabel(c,'Text','-','Tag',nm{k,2},'FontSize',16,'FontWeight','bold');
end
cl = uilabel(gP,'Text','','Tag','v3Class','WordWrap','on'); cl.Layout.Row = 3; cl.Layout.Column = [1 3];
ax = newAxes(gP,'v3Stack',4,[1 3]); ax.Toolbar.Visible = 'off';
h = uilabel(gP,'Text','Updates as you type: there is no separate Analyze button.','FontColor',[0.35 0.38 0.44]); h.Layout.Row = 5; h.Layout.Column = [1 3];
pL = uipanel(g,'Title','Layup','FontWeight','bold'); pL.Layout.Row = 3; pL.Layout.Column = 3;
gL = uigridlayout(pL,[2 1]); gL.RowHeight = {'1x','fit'};
uitable(gL,'Tag','v3Layers','ColumnName',{'Material','Angle [deg]','t [mm]'},'ColumnEditable',true(1,3),'ColumnWidth',{220,'auto','auto'}, ...
    'CellEditCallback',guarded(fig,@() layupCell(fig)),'CellSelectionCallback',@(~,ev) setappdata(fig,'selL',unique(ev.Indices(:,1))'));
gB = uigridlayout(gL,[1 5]); gB.Padding = [0 0 0 0];
ops = {'Add','add';'Delete','delete';'Up','up';'Down','down';'Mirror','mirror'};
for k = 1:5
    uibutton(gB,'Text',ops{k,1},'Tag',['v3Lay' ops{k,1}],'ButtonPushedFcn',guarded(fig,@() layupOp(fig,ops{k,2})));
end
end
