function studyRun(fig)
% STUDYRUN  Run study: modelStudy on the model, the result into m.res.study, Results > Studies drawn and shown; status line as the
% old GUI's ('Study failed: <reason>' in red). Basis values need no laminate analysis.
% Module: gui (private)  |  used by: guiStudies
m = getappdata(fig,'model');
if getappdata(fig,'stale') && ~startsWith(m.study.kind,'Basis values'), error('The laminate inputs have an error (see the status line): fix it first.'); end
setStatus(fig,'Study running...','info'); drawnow; o = struct(); cD = [];
if startsWith(m.study.kind,'Monte Carlo')                          % a cancelable progress dialog, as the old GUI's
    dlg = uiprogressdlg(fig,'Title',m.study.kind,'Message',sprintf('%d samples ...',m.study.mcN),'Cancelable','on');
    cD = onCleanup(@() delete(dlg)); o.progress = @(f) studyProgress(dlg,f); %#ok<NASGU> cleared below
end
try
    r = modelStudy(m,o);
catch ME
    setStatus(fig,['Study failed: ' ME.message],'error'); return
end
clear cD                                                            % closes the dialog before the drawing
m.res.study = r; setappdata(fig,'model',m); studyResults(fig); setStatus(fig,r.msg,'ok');
goStep(fig,4); set(findall(fig,'Tag','v3ResPages'),'Value',13); resultsShow(fig);
end
