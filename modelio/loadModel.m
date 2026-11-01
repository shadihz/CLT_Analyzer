function model = loadModel(file)
% LOADMODEL  read a model file written by saveModel and check that it can be used.
%   Errors for foreign / newer files; WARNS if the inputs no longer match the stored hash
%   (file edited by hand, or created with another MATLAB release).
% Module: modelio (public)
if ~isfile(file), error('loadModel:file','File not found: %s',file); end
d = load(file);
if ~isfield(d,'model') || ~isfield(d.model,'meta') || ~isfield(d.model,'inputs')
    error('loadModel:format','This is not a model file of this program.');
end
model = d.model;
if model.meta.format > modelFormatVersion()
    error('loadModel:version','The file uses format %d, newer than this program (%d). Update the program.', ...
        model.meta.format,modelFormatVersion());
end
if model.meta.format < modelFormatVersion()
    error('loadModel:version','The file uses the old format %d (this program: %d).',model.meta.format,modelFormatVersion());
end
if ~isempty(model.meta.hash) && ~strcmp(modelHash(model.inputs),model.meta.hash)
    warning('loadModel:hash','The inputs differ from the stored hash (edited file or another MATLAB release).');
end
end
