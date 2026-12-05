function studyRun(fig)
% STUDYRUN  Run study: modelStudy on the model, the result into m.res.study, Results > Studies drawn and shown; status line as the
% old GUI's ('Study failed: <reason>' in red). Basis values need no laminate analysis.
% Module: gui (private)  |  used by: guiStudies
m = getappdata(fig,'model');
if getappdata(fig,'stale') && ~startsWith(m.study.kind,'Basis values'), error('The laminate inputs have an error (see the status line): fix it first.'); end
setStatus(fig,'Study running...','info'); drawnow;
try
    r = modelStudy(m);
catch ME
    setStatus(fig,['Study failed: ' ME.message],'error'); return
end
m.res.study = r; setappdata(fig,'model',m); studyResults(fig); setStatus(fig,r.msg,'ok');
goStep(fig,4); set(findall(fig,'Tag','v3ResPages'),'Value',13); resultsShow(fig);
end
