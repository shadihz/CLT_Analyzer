function fileExportMats(fig)
% FILEEXPORTMATS  File > Export materials (CSV)...: the project materials with their imported statistics (exportMaterialCSV; old GUI
% exportMats).
% Module: gui (private)  |  used by: shellMenus
[f,p] = uiputfile('*.csv','Export materials','materials.csv'); if isequal(f,0), return; end
m = getappdata(fig,'model');
try
    exportMaterialCSV(fullfile(p,f),m.mats,m.matStats);
catch ME
    setStatus(fig,['Warning: materials not saved (' ME.message ')'],'error'); return
end
setStatus(fig,['Materials saved to ' fullfile(p,f)],'ok');
end
