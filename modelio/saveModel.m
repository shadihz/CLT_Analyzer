function model = saveModel(file,model)
% SAVEMODEL  write a model struct (fields: inputs, results, notes) to a .mat file with metadata.
%   meta (modelMeta): format version, program name and version, save time, MATLAB release, SHA-256 hash of the inputs.
% Module: modelio (public)
model.meta = modelMeta(model.inputs);
if ~isfield(model,'notes'), model.notes = ''; end
save(file,'model','-v7');
end
