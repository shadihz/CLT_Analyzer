function v = csvNum(s,num)
% Module: materials (private)  |  used by: csvLong, csvWide
% number of a CSV field with the file's number parser; NaN for an empty field
if isempty(s), v = NaN; else, v = num(s); end
end
