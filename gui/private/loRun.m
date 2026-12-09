function loRun(fig)
% LORUN  Run optimisation: modelLayupOpt, the result into m.res.lo, Results > Layup optimisation drawn and shown; status as the old
% GUI's ('Layup optimisation failed: <reason>' in red; red also when no design satisfies the rules).
% Module: gui (private)  |  used by: guiLayupOpt
if getappdata(fig,'stale'), error('The laminate inputs have an error (see the status line): fix it first.'); end
setStatus(fig,'Layup optimisation running...','info'); drawnow; m = getappdata(fig,'model');
try
    r = modelLayupOpt(m);
catch ME
    setStatus(fig,['Layup optimisation failed: ' ME.message],'error'); return
end
m.res.lo = r; setappdata(fig,'model',m); setappdata(fig,'plSel_v3OpTab',[]); loResults(fig);
setStatus(fig,r.msg,ternary(r.ok,'ok','error'));
goStep(fig,4); set(findall(fig,'Tag','v3ResPages'),'Value',14); resultsShow(fig);
end
