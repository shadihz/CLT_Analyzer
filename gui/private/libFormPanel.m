function libFormPanel(fig,lib,g)
% LIBFORMPANEL  right side of the library window: name, source, the five form tabs built from materialSchema (fields libF_<prop>),
% the statistics table and the Save to my library / Done buttons.
% Module: gui (private)  |  used by: guiMaterialLibrary
p = uigridlayout(g,[4 1]); p.RowHeight = {30,'fit','1x',34}; p.Padding = [0 0 0 0];
gh = uigridlayout(p,[1 2]); gh.ColumnWidth = {'1x','1x'}; gh.Padding = [0 0 0 0];
uieditfield(gh,'Tag','libName','FontWeight','bold','ValueChangedFcn',guarded(fig,@() libRename(fig,lib)));
uilabel(p,'Tag','libSource','Text','','WordWrap','on','FontColor',[0.35 0.38 0.44]);
tabs = uitabgroup(p,'Tag','libTabs'); names = {'Stiffness','Strength','Thermal & moisture','Failure parameters'};
sch = materialSchema(); grp = libGroup({sch.prop});
for t = 1:4
    ids = find(grp == t); nq = numel(ids) + 3*(t == 3); gt = uigridlayout(uitab(tabs,'Title',names{t}),[ceil(nq/3)*2 3]);
    gt.RowHeight = repmat({'fit'},1,ceil(nq/3)*2); gt.Scrollable = 'on';
    for q = 1:numel(ids)
        j = ids(q); r = 2*ceil(q/3) - 1; c = mod(q-1,3) + 1;
        lb = uilabel(gt,'Text',sch(j).header); lb.Layout.Row = r; lb.Layout.Column = c;
        ed = uieditfield(gt,'numeric','Tag',['libF_' sch(j).prop],'ValueChangedFcn',guarded(fig,@() libField(fig,lib,j)));
        ed.Layout.Row = r + 1; ed.Layout.Column = c;
    end
    if t == 3, libHygFields(fig,lib,gt,numel(ids)); end
end
gS = uigridlayout(uitab(tabs,'Title','Statistics'),[1 1]);
uitable(gS,'Tag','libStats','ColumnName',{'Property','Mean','SD','n','Source'});
gB = uigridlayout(p,[1 4]); gB.ColumnWidth = {'1x',130,150,100}; gB.Padding = [0 0 0 0];
uilabel(gB,'Text','Values are typical literature data unless a source is named: verify before real design.','FontColor',[0.35 0.38 0.44]);
uibutton(gB,'Text','Fit shear law...','Tag','libFitShear','ButtonPushedFcn',guarded(fig,@() libShearFit(fig,lib)), ...
    'Tooltip','K, n of the selected material from a pasted shear curve (gamma tau) or a +-45 tension test (sx ex ey, ASTM D3518).');
uibutton(gB,'Text','Save to my library','Tag','libSaveMine','ButtonPushedFcn',guarded(fig,@() libAction(fig,lib,'mine')), ...
    'Tooltip','Save the imported materials of the project (those with statistics) to your user library.');
uibutton(gB,'Text','Done','Tag','libDone','FontWeight','bold','ButtonPushedFcn',@(~,~) delete(lib));
end
