function s = oldPart(s,in,f)
% OLDPART  the settings part in.(f) of an old model file over the defaults s; older files keep the defaults of the newer settings
% (old GUI apStudy, apLayupOpt).
% Module: gui (private)  |  used by: modelImportOld
if ~isfield(in,f), return; end
for g = fieldnames(in.(f))', if isfield(s,g{1}), s.(g{1}) = in.(f).(g{1}); end, end
end
