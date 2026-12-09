function fileReproduce(fig,M)
% FILEREPRODUCE  re-compute the results saved in model file M and say on the status line whether they reproduce (laminate; the plate,
% solved again, when the file has a plate result; old GUI apReproduce).
% Module: gui (private)  |  used by: fileOpen
m = getappdata(fig,'model'); now = modelResultsOld(m); msg = ''; dv = 0;
if ~isempty(M.results.lam), d = compareResults(M.results.lam,now.lam); dv = max(dv,d); msg = sprintf('%s Laminate: max relative deviation %.1e.',msg,d); end
if ~isempty(M.results.plate)
    try
        m.res.plate = modelPlateSolve(m,'static'); setappdata(fig,'model',m); plateResultsView(fig); now = modelResultsOld(m);
        d = compareResults(M.results.plate,now.plate); dv = max(dv,d); msg = sprintf('%s Plate: max deviation %.1e.',msg,d);
    catch
        msg = sprintf('%s The plate did not solve.',msg); dv = Inf;
    end
end
if dv < 1e-6, setStatus(fig,['Model loaded. Results reproduce the saved ones.' msg],'ok');
else, setStatus(fig,['Model loaded. Results do NOT reproduce the saved ones.' msg],'warn');
end
end
