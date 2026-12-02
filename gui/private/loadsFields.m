function F = loadsFields()
% LOADSFIELDS  the step 2 controls and their m.env fields (one place for loadsView and loadsEdit); loads are v3Load1-6 -> m.loads.
% Module: gui (private)  |  used by: loadsView, loadsEdit
F = {'v3EnvOn','on';'v3EnvT','T';'v3EnvTsf','Tsf';'v3EnvM','Mc';'v3EnvDTz','dTz';'v3EnvMoist','moist'; ...
    'v3EnvRH','RH';'v3EnvDays','days';'v3EnvFaces','faces';'v3EnvDeg','degrade'};
end
