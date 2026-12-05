function studyResults(fig)
% STUDYRESULTS  Results > Studies from m.res.study: plot and table (empty when no study belongs to the current inputs).
% Module: gui (private)  |  used by: studyRun, resultsView, plateChanged
ax = findall(fig,'Tag','v3SdAx'); t = findall(fig,'Tag','v3SdTab');
if isempty(ax), return; end
r = getappdata(fig,'model').res.study; studyDraw(ax,r);
if isempty(r), set(t,'Data',{},'ColumnName',{}); else, set(t,'Data',r.data,'ColumnName',r.colN); end
end
