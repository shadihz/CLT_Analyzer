function fileReport(fig)
% FILEREPORT  File > Export report...: Word / PDF (MATLAB Report Generator) with the model fingerprint (modelSummary, input hash) and
% the plots of the Results pages that have content, or text only; refused while the inputs have an error (old GUI exportReport).
% Module: gui (private)  |  used by: shellMenus
if getappdata(fig,'stale'), setStatus(fig,'Warning: report not saved, the inputs have an error: the report belongs to older inputs.','error'); return; end
[f,p] = uiputfile({'*.docx','Word document (*.docx)';'*.pdf','PDF (*.pdf)';'*.txt','Text only (*.txt)'},'Save report','CLT_report.docx');
if isequal(f,0), return; end
file = fullfile(p,f); [~,~,e] = fileparts(f); fp = {}; ax = []; note = ''; m = getappdata(fig,'model');
if ~strcmpi(e,'.txt') && exist('mlreportgen.dom.Document','class') ~= 8, file = fullfile(p,[erase(f,e) '.txt']); note = ' (MATLAB Report Generator not installed: text only)';
elseif ~strcmpi(e,'.txt')
    M = struct('inputs',modelExportOld(m),'results',modelResultsOld(m),'notes',''); M.meta = modelMeta(M.inputs);
    a = inputdlg('Note for this report (specimen, data source, purpose):','Export report',[3 60],{''}); if ~isempty(a), M.notes = strjoin(cellstr(a{1}),' '); end
    fp = modelSummary(M); ax = findall(fig,'Type','axes'); ax = ax(arrayfun(@(x) ~isempty(x.Children),ax));
end
setStatus(fig,'Writing the report...','info'); drawnow;
try
    exportReportDoc(file,m.res.report,fp,ax);
catch ME
    setStatus(fig,['Warning: report not saved, cannot write ' file ' (' ME.message ')'],'error'); return
end
setStatus(fig,['Report saved to ' file note],'ok');
end
