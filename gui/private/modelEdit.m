function modelEdit(fig,tag)
% MODELEDIT  an input control of step 2 or 3 (Tag) into the model (guiFields; loads and mechanism switches by number); then the
% laminate is analysed, or for a plate input the plate model is updated (plateChanged: no laminate analysis needed).
% Module: gui (private)  |  used by: guiStepLoads, envRow, envBox, envAdvancedBlock, guiStepAnalysis, mechAdvancedBlock, plate tabs
m = getappdata(fig,'model'); v = get(findall(fig,'Tag',tag),'Value');
n = [sscanf(tag,'v3Load%d') sscanf(tag,'v3MechOn%d') sscanf(tag,'v3MechCrit%d')];
if startsWith(tag,'v3Load')
    m.loads(n) = v;
elseif startsWith(tag,'v3MechOn')
    m.fail.mech.on(n) = v;
elseif startsWith(tag,'v3MechCrit')
    m.fail.mech.crit(n) = v;
else
    F = guiFields(); m = modelField(m,F{strcmp(F(:,1),tag),2},v);
end
if startsWith(tag,'v3Pl'), plateChanged(fig,m,tag); return; end
if startsWith(tag,{'v3Sd','v3Op'}), setappdata(fig,'model',m); return; end   % a study or optimisation setting: nothing to re-analyse
setappdata(fig,'model',m);
refreshLaminate(fig);
end
