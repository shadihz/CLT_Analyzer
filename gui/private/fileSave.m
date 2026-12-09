function fileSave(fig)
% FILESAVE  File > Save model...: the model in the old model-file format (modelExportOld, modelResultsOld, saveModel with the input
% hash) with a note; refused while the inputs have an error (old GUI saveModelGui).
% Module: gui (private)  |  used by: shellMenus
if getappdata(fig,'stale'), error('The inputs have an error (see the status line): the results would belong to older inputs. Fix it first.'); end
[f,p] = uiputfile('*.mat','Save model','model.mat'); if isequal(f,0), return; end
m = getappdata(fig,'model'); M = struct('inputs',modelExportOld(m),'results',modelResultsOld(m),'notes','');
a = inputdlg('Note for this model (specimen, data source, purpose):','Save model',[3 60],{''});
if ~isempty(a), M.notes = strjoin(cellstr(a{1}),' '); end
M = saveModel(fullfile(p,f),M);
setStatus(fig,sprintf('Model saved: %s  (input hash %s...)',f,M.meta.hash(1:12)),'ok');
end
