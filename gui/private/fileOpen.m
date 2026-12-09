function fileOpen(fig)
% FILEOPEN  File > Open model...: an old model file into the model (modelImportOld), analysed, every page redrawn, then the saved
% results re-computed and compared (fileReproduce); a file that cannot be analysed is reported as such (old GUI loadModelGui,
% applyModel).
% Module: gui (private)  |  used by: shellMenus
[f,p] = uigetfile('*.mat','Load model'); if isequal(f,0), return; end
M = loadModel(fullfile(p,f)); m = getappdata(fig,'model');
try
    m = modelImportOld(m,M.inputs);
catch ME
    error('The file does not fit this program version: %s',ME.message);
end
m.res.plate = []; m.res.plateCv = []; m.res.study = []; m.res.lo = []; setappdata(fig,'model',m); setappdata(fig,'plQuery',{});
plateView(fig); studyView(fig);
try
    refreshLaminate(fig);
catch ME
    setStatus(fig,['Model loaded, but its inputs cannot be analysed. ' ME.message],'error'); return
end
fileReproduce(fig,M);
uialert(fig,strjoin(modelSummary(M),newline),'Model loaded','Icon','info');
end
