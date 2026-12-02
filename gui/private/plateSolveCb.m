function plateSolveCb(fig,kind)
% PLATESOLVECB  a Solve button of Analysis > Plate: the analysis (modelPlateSolve), its result into m.res.plate (a convergence study
% also into m.res.plateCv), Results > Plate redrawn and shown, the status line as the old GUI's plate status.
% Module: gui (private)  |  used by: plateTabSolve
if getappdata(fig,'stale'), error('The laminate inputs have an error (see the status line): fix it first.'); end
setStatus(fig,'Solving...','info'); drawnow;
m = getappdata(fig,'model'); setappdata(fig,'plQuery',{});   % a query belongs to the result it was made on
try
    pr = modelPlateSolve(m,kind);
catch ME
    if ~strcmp(kind,'convergence'), rethrow(ME); end
    setStatus(fig,['Convergence study: ' ME.message],'error'); return      % the old GUI's wording for this analysis
end
m.res.plate = pr; if strcmp(kind,'convergence'), m.res.plateCv = pr; end
setappdata(fig,'model',m);
nBad = plateResultsView(fig);
[t,k] = plateStatus(pr,nBad); setStatus(fig,t,k);
pg = struct('static',8,'transient',10,'modal',9,'buckle',9,'convergence',11);
goStep(fig,4); set(findall(fig,'Tag','v3ResPages'),'Value',pg.(kind)); resultsShow(fig);
end
