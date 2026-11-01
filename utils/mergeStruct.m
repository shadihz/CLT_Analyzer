function s = mergeStruct(s,t)
% MERGESTRUCT  copy every field of t into s (fields of t overwrite fields of s with the same name).
% Used by the GUI to assemble the plate input from the section readers (geometry, supports, loads, analysis).
% Module: utils (public)  |  used by: <GUI>, validation
fn = fieldnames(t);
for k = 1:numel(fn), s.(fn{k}) = t.(fn{k}); end
end
