function modelView(fig)
% MODELVIEW  the input controls of steps 2 and 3 from the model (e.g. after Load example or a refused edit); the environment
% info line from the current results (kept while stale).
% Module: gui (private)  |  used by: refreshLaminate, plateView
loMats(fig); m = getappdata(fig,'model'); F = guiFields();    % the optimisation's material list first: its value is set below
for k = 1:6, set(findall(fig,'Tag',sprintf('v3Load%d',k)),'Value',m.loads(k)); end
for k = 1:size(F,1), set(findall(fig,'Tag',F{k,1}),'Value',modelField(m,F{k,2})); end
for k = 1:7
    set(findall(fig,'Tag',sprintf('v3MechOn%d',k)),'Value',m.fail.mech.on(k));
    set(findall(fig,'Tag',sprintf('v3MechCrit%d',k)),'Value',m.fail.mech.crit(k));
end
if ~getappdata(fig,'stale') && ~isempty(m.res.R), set(findall(fig,'Tag','v3EnvInfo'),'Text',envInfoText(m.res)); end
end
