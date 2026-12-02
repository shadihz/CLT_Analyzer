function loadsView(fig)
% LOADSVIEW  step 2 from the model (e.g. after Load example); the info line from the current results (kept while stale).
% Module: gui (private)  |  used by: refreshLaminate
m = getappdata(fig,'model'); F = loadsFields();
for k = 1:6, set(findall(fig,'Tag',sprintf('v3Load%d',k)),'Value',m.loads(k)); end
for k = 1:size(F,1), set(findall(fig,'Tag',F{k,1}),'Value',m.env.(F{k,2})); end
if ~getappdata(fig,'stale') && ~isempty(m.res.R), set(findall(fig,'Tag','v3EnvInfo'),'Text',envInfoText(m.res)); end
end
