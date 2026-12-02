function envBox(fig,g,text,tag)
% ENVBOX  a check box of step 2 that writes its model field (loadsFields) and re-analyses.
% Module: gui (private)  |  used by: guiStepLoads, envAdvancedBlock
uicheckbox(g,'Text',text,'Tag',tag,'ValueChangedFcn',guarded(fig,@() loadsEdit(fig,tag)));
end
