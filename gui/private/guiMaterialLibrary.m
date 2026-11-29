function lib = guiMaterialLibrary(fig)
% GUIMATERIALLIBRARY  the material library window of the workflow GUI (plan W2b decision 2): search, the scopes In project /
% Library / My library, one form per material (Stiffness, Strength, Thermal & moisture, Failure parameters, Statistics), and
% Add to project, New, Import, Remove from project, Save to my library. Edits of project materials re-analyse at once.
% Module: gui (private)  |  used by: guiStepLayup (Materials...), shellMenus (File > Materials...)
lib = getappdata(fig,'libWin');
if ~isempty(lib) && isvalid(lib), figure(lib); return; end
lib = uifigure('Name','Material library','Tag','v3Library','Position',figPos(1100,700));
setappdata(fig,'libWin',lib); setappdata(lib,'scope','project');
g = uigridlayout(lib,[1 2]); g.ColumnWidth = {330,'1x'};
gl = uigridlayout(g,[6 1]); gl.RowHeight = {'fit',30,30,'1x','fit','fit'}; gl.Padding = [0 0 0 0];
uilabel(gl,'Text','Search');
uieditfield(gl,'Tag','libSearch','ValueChangedFcn',guarded(fig,@() libList(fig,lib)));
gs = uigridlayout(gl,[1 3]); gs.Padding = [0 0 0 0]; gs.ColumnSpacing = 4;
sc = {'In project','project','libScopeProject';'Library','library','libScopeLibrary';'My library','mine','libScopeMine'};
for k = 1:3, uibutton(gs,'Text',sc{k,1},'Tag',sc{k,3},'ButtonPushedFcn',guarded(fig,@() libScope(fig,lib,sc{k,2}))); end
uilistbox(gl,'Tag','libList','Items',{},'ValueChangedFcn',guarded(fig,@() libForm(fig,lib)));
gb = uigridlayout(gl,[2 2]); gb.Padding = [0 0 0 0]; gb.RowHeight = {32,32};
uibutton(gb,'Text','Add to project','Tag','libAdd','FontWeight','bold','ButtonPushedFcn',guarded(fig,@() libAction(fig,lib,'add')));
uibutton(gb,'Text','New','Tag','libNew','ButtonPushedFcn',guarded(fig,@() libAction(fig,lib,'new')));
uibutton(gb,'Text','Import (CSV, PDF)...','Tag','libImport','ButtonPushedFcn',guarded(fig,@() libAction(fig,lib,'import')), ...
    'Tooltip','Materials with mean, SD, n and source: a CSV file (see docs/material_import_template.csv), or an NCAMP / CMH-17 table document as PDF or layout text.');
uibutton(gb,'Text','Remove from project','Tag','libRemove','ButtonPushedFcn',guarded(fig,@() libAction(fig,lib,'remove')));
uicheckbox(gl,'Text','import strengths as B-basis','Tag','matBasis','Tooltip','Import strengths as normal B-basis values (mean - kB SD, STAT17 factors) where SD and n are given.');
libFormPanel(fig,lib,g);
libScope(fig,lib,'project');
end
