function d = csvWideCell(H,c,g,col,num,nm,src)
% Module: materials (private)  |  used by: csvWide
% record of column c of a wide-layout row (empty when the column is not a property, a _sd / _cov / _n column, or empty);
% g(i) gives field i of the row, col(names) the column of a header
d = struct('name',{},'prop',{},'val',{},'sd',{},'n',{},'unit',{},'src',{});
base = strtrim(regexprep(H{c},'\[.*\]','')); p = csvProp(base);
if any(endsWith(base,{'_sd','_cov','_n'})) || isempty(p) || isempty(g(c)), return; end
un = regexp(H{c},'\[(.*)\]','tokens','once'); u = ''; if ~isempty(un), u = un{1}; end
v = num(g(c)); sdv = csvNum(g(col({[base '_sd']})),num); cvv = csvNum(g(col({[base '_cov']})),num); if ~isnan(cvv), sdv = cvv/100*v; end
d = struct('name',nm,'prop',p,'val',v,'sd',sdv,'n',csvNum(g(col({[base '_n']})),num),'unit',u,'src',src);
end
