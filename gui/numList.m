function v = numList(s,what)
% NUMLIST  positive numbers separated by commas, spaces or semicolons ('' = none); parsed, not evaluated
% Module: gui (public)  |  used by: hygImport
v = []; s = strtrim(s);
if ~isempty(s), v = str2double(regexp(s,'[,;\s]+','split')); end
if any(~(v > 0)), error('%s: positive numbers separated by commas, one per material.',what); end
end
