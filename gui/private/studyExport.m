function studyExport(fig)
% STUDYEXPORT  the table of the last study as CSV (old GUI exportStudy; a sweep or DOE: its full table).
% Module: gui (private)  |  used by: resultsPages
r = getappdata(fig,'model').res.study;
if isempty(r), setStatus(fig,'Study: run a study first.','error'); return; end
[f,p] = uiputfile('*.csv','Export study','study.csv'); if isequal(f,0), return; end
try
    writetable(r.T,fullfile(p,f));
catch ME
    setStatus(fig,['Warning: study not saved, cannot write ' fullfile(p,f) ' (' ME.message ')'],'error'); return
end
setStatus(fig,['Study table saved to ' fullfile(p,f)],'ok');
end
