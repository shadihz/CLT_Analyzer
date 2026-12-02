function modelEdit(fig,tag)
% MODELEDIT  an input control of step 2 or 3 (Tag) into the model (guiFields; loads and mechanism switches by number), then analyse.
% Module: gui (private)  |  used by: guiStepLoads, envRow, envBox, envAdvancedBlock, guiStepAnalysis, mechAdvancedBlock
m = getappdata(fig,'model'); v = get(findall(fig,'Tag',tag),'Value');
n = [sscanf(tag,'v3Load%d') sscanf(tag,'v3MechOn%d') sscanf(tag,'v3MechCrit%d')];
if startsWith(tag,'v3Load')
    m.loads(n) = v;
elseif startsWith(tag,'v3MechOn')
    m.fail.mech.on(n) = v;
elseif startsWith(tag,'v3MechCrit')
    m.fail.mech.crit(n) = v;
else
    F = guiFields(); p = strsplit(F{strcmp(F(:,1),tag),2},'.'); m = setfield(m,p{:},v);
end
setappdata(fig,'model',m);
refreshLaminate(fig);
end
