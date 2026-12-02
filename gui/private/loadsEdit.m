function loadsEdit(fig,tag)
% LOADSEDIT  a step 2 control (Tag) into the model (m.loads or the m.env field of loadsFields), then analyse.
% Module: gui (private)  |  used by: guiStepLoads, envRow, envBox, envAdvancedBlock
m = getappdata(fig,'model'); v = get(findall(fig,'Tag',tag),'Value');
if startsWith(tag,'v3Load')
    m.loads(sscanf(tag,'v3Load%d')) = v;
else
    F = loadsFields(); m.env.(F{strcmp(F(:,1),tag),2}) = v;
end
setappdata(fig,'model',m);
refreshLaminate(fig);
end
