function fileBatch(fig)
% FILEBATCH  File > Batch run model files...: the chosen files analysed one after the other (modelBatch); the table on Results >
% Studies (user decision, plan S7); the window's model keeps its inputs.
% Module: gui (private)  |  used by: shellMenus
[f,p] = uigetfile('*.mat','Batch run model files','MultiSelect','on'); if isequal(f,0), return; end
m = getappdata(fig,'model'); r = modelBatch(fullfile(p,cellstr(f)),m);
m.res.study = r; setappdata(fig,'model',m); studyResults(fig); setStatus(fig,r.msg,'ok');
goStep(fig,4); set(findall(fig,'Tag','v3ResPages'),'Value',13); resultsShow(fig);
end
