function m = modelImportOld(m,in)
% MODELIMPORTOLD  an old-GUI model file's inputs (m.inputs = in) into a workflow-GUI model: material table (older layouts padded,
% matsUpgrade), layers, loads, environment with the per-material k3 / D3 / Mm lists (envImport), failure settings and nonlinear shear
% (failImport), free-edge width, imported statistics, plate (plateImport), study and layup optimisation settings, view choices.
% Older files get the defaults of the newer inputs, as the old GUI's applyModel. Large deflection and the mode count are not in old
% files: the model keeps its own. Inverse: modelExportOld. Plan W2b S4a (plate), S5 / S6 (study, lo), S7a (the rest).
% Module: gui (public)  |  used by: fileOpen, validation
m.mats = matsUpgrade(in.materials); m.layers = in.layers; m.loads = in.loads(:);
m = envImport(m,in);
m = failImport(m,in);
m.fe = oldPart(m.fe,in,'fe');
m.matStats = m.matStats([],:); if isfield(in,'matStats') && ~isempty(in.matStats), m.matStats = struct2table(in.matStats(:),'AsArray',true); end
m.plate = plateImport(m.plate,in);
m.study = oldPart(studyDefault(),in,'study'); m.lo = oldPart(loDefault(),in,'lo'); m.view = oldPart(m.view,in,'view');
end
