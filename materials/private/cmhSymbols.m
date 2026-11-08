function sym = cmhSymbols(s,lb,la,lc)
% Module: materials (private)  |  used by: cmhBlock
% tokens left of the row label (the property symbol, its superscripts and unit); row labels shift a few columns between properties
if isempty(lb), left = s(1:min(numel(s),lc - 1)); else, left = s(1:la-1); end
left = regexprep(left,['(?<=^|\s)([FEG' char(957) '])\s(\d)'],'$1$2');  % 'E 2t' printed with a space
sym = regexp(left,'\S+','match');
end
