function model = saveModel(file,model)
% SAVEMODEL  write a model struct (fields: inputs, results, notes) to a .mat file with metadata.
%   meta: format version, program name, save time, MATLAB release, SHA-256 hash of the inputs.
% Module: modelio (public)
model.meta = struct('format',modelFormatVersion(),'tool','CLT Laminate Analyzer (modular)', ...
    'saved',datestr(now,31),'matlab',version,'hash',modelHash(model.inputs)); %#ok<TNOW1,DATST>
if ~isfield(model,'notes'), model.notes = ''; end
save(file,'model','-v7');
end
