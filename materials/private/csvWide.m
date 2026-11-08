function D = csvWide(L,H,spl,num)
% Module: materials (private)  |  used by: importMaterialCSV
% records of a wide-layout CSV (one row per material: name, property columns 'E1' or 'E1 [GPa]', <property>_sd / _cov / _n,
% environment, source); unknown columns are skipped
col = @(nm) find(ismember(H,nm),1);
iM = col({'name','material'}); iE = col({'environment','env','condition'}); iR = col({'source','reference'});
if isempty(iM), error('importMaterialCSV:format','The header needs ''property'' and ''value'' (long layout) or a ''name'' column (wide layout).'); end
D = struct('name',{},'prop',{},'val',{},'sd',{},'n',{},'unit',{},'src',{});
for r = 2:numel(L)
    f = spl(L{r}); g = @(i) csvField(f,i); nm = g(iM); if ~isempty(g(iE)), nm = sprintf('%s (%s)',nm,g(iE)); end
    for c = 1:numel(H), D = [D csvWideCell(H,c,g,col,num,nm,g(iR))]; end %#ok<AGROW>
end
end
