function lo = loExportNew(lo)
% LOEXPORTNEW  the layup optimisation settings for the model file: the fields added after release 3.0 (FE re-ranking X32b, single
% plies, balanced, real DD stack X34) only when they differ from the default, so that a model without them keeps the old inputs
% and its input hash; import fills the defaults back (oldPart with loDefault).
% Module: gui (private)  |  used by: modelExportOld
d = loDefault();
for f = {'feOn','feK','single','balanced','ddReal'}
    if isfield(lo,f{1}) && isequal(lo.(f{1}),d.(f{1})), lo = rmfield(lo,f{1}); end
end
end
