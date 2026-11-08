function s = csvField(f,i)
% Module: materials (private)  |  used by: csvLong, csvWide
% field i of a split CSV line ('' when the column is missing or the line is short)
if isempty(i) || i > numel(f), s = ''; else, s = f{i}; end
end
