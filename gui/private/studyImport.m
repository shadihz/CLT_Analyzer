function s = studyImport(in)
% STUDYIMPORT  the study part of an old model file (in.study); older files keep the defaults of the newer settings (old GUI apStudy).
% Module: gui (private)  |  used by: modelImportOld
s = studyDefault();
if ~isfield(in,'study'), return; end
for f = fieldnames(in.study)', if isfield(s,f{1}), s.(f{1}) = in.study.(f{1}); end, end
end
