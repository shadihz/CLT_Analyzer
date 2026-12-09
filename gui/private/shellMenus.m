function shellMenus(fig)
% SHELLMENUS  File (Open model, Save model, Load example, Materials..., Close), View (Text size) and Help (About) menus of the workflow GUI.
% Module: gui (private)  |  used by: guiShell
mF = uimenu(fig,'Text','File');
uimenu(mF,'Text','Open model...','Tag','v3MenuOpen','MenuSelectedFcn',guarded(fig,@() fileOpen(fig)));
uimenu(mF,'Text','Save model...','Tag','v3MenuSave','MenuSelectedFcn',guarded(fig,@() fileSave(fig)));
mE = uimenu(mF,'Text','Load example','Separator','on');
exs = exampleLibrary();
for k = 1:numel(exs)
    uimenu(mE,'Text',sprintf('%d  %s',k,exs{k}.title),'Tag',sprintf('v3Ex%d',k),'MenuSelectedFcn',guarded(fig,@() loadExample(fig,k)));
end
uimenu(mF,'Text','Materials...','Tag','v3MenuMaterials','MenuSelectedFcn',guarded(fig,@() guiMaterialLibrary(fig)));
uimenu(mF,'Text','Close','Separator','on','MenuSelectedFcn',@(~,~) delete(fig));
mV = uimenu(fig,'Text','View'); mT = uimenu(mV,'Text','Text size');
sz = {'Small',0.85;'Normal',1;'Large',1.2};
for k = 1:3, uimenu(mT,'Text',sz{k,1},'MenuSelectedFcn',guarded(fig,@() scaleText(fig,sz{k,2}))); end
mH = uimenu(fig,'Text','Help');
uimenu(mH,'Text','About','MenuSelectedFcn',@(~,~) uialert(fig,['Classical laminate theory, failure, hygrothermal effects and plate FE. ' ...
    'Workflow: 1 Material & layup, 2 Loads & environment, 3 Analysis, 4 Results. MIT license.'],'About CLT Laminate Analyzer','Icon','info'));
end
