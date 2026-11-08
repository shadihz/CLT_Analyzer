function [v,c] = numbersAt(s)
% Module: materials (private)  |  used by: the table-document parsers
% numbers standing alone in a layout-text line (not footnote marks like (3)) and their centre columns
[t,a,b] = regexp(s,'(?<=^|\s)-?\d+\.?\d*(?=\s|$)','match','start','end'); v = str2double(t); c = (a + b)/2;
end
