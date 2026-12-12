function shellMenus(fig)
% SHELLMENUS  File (Open model, Save model, Load example, Materials, Export materials, Export report, Batch run, Close), View (Text
% size, Maximise window) and Help (Plate guide, About) menus of the workflow GUI.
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
uimenu(mF,'Text','Export materials (CSV)...','Tag','v3MenuExportMats','MenuSelectedFcn',guarded(fig,@() fileExportMats(fig)));
uimenu(mF,'Text','Export report...','Tag','v3MenuReport','Separator','on','MenuSelectedFcn',guarded(fig,@() fileReport(fig)));
uimenu(mF,'Text','Batch run model files...','Tag','v3MenuBatch','MenuSelectedFcn',guarded(fig,@() fileBatch(fig)));
uimenu(mF,'Text','Close','Separator','on','MenuSelectedFcn',@(~,~) delete(fig));
mV = uimenu(fig,'Text','View'); mT = uimenu(mV,'Text','Text size');
sz = {'Small',0.85;'Normal',1;'Large',1.2};
for k = 1:3, uimenu(mT,'Text',sz{k,1},'MenuSelectedFcn',guarded(fig,@() scaleText(fig,sz{k,2}))); end
uimenu(mV,'Text','Maximise window','Tag','v3MenuMax','MenuSelectedFcn',guarded(fig,@() viewMaximise(fig)));
mH = uimenu(fig,'Text','Help');
uimenu(mH,'Text','Plate guide','Tag','v3MenuGuide','MenuSelectedFcn',guarded(fig,@() helpGuide()));
uimenu(mH,'Text','About','MenuSelectedFcn',@(~,~) uialert(fig,['Classical laminate theory, failure, hygrothermal effects and plate FE. ' ...
    'Workflow: 1 Material & layup, 2 Loads & environment, 3 Analysis, 4 Results. Version ' appVersion() '. MIT license.'],'About CLT Laminate Analyzer','Icon','info'));
end
