function [D,warn] = csvLong(L,H,spl,num)
% Module: materials (private)  |  used by: importMaterialCSV
% records of a long-layout CSV (one row per property: material, property, value or mean, optional environment, sd, cov, n, unit, source)
col = @(nm) find(ismember(H,nm),1);
iP = col({'property'}); iV = col({'value','mean'}); iM = col({'material','name'}); iE = col({'environment','env','condition'});
iS = col({'sd','stdev','std'}); iC = col({'cov','cv','cv(%)','cov(%)'}); iN = col({'n','no. specimens','specimens'});
iU = col({'unit','units'}); iR = col({'source','reference'});
if isempty(iM), error('importMaterialCSV:format','Long layout: a column ''material'' (or ''name'') is needed.'); end
D = struct('name',{},'prop',{},'val',{},'sd',{},'n',{},'unit',{},'src',{}); warn = {};
for r = 2:numel(L)
    f = spl(L{r}); g = @(i) csvField(f,i);
    nm = g(iM); if ~isempty(g(iE)), nm = sprintf('%s (%s)',nm,g(iE)); end
    p = csvProp(g(iP)); if isempty(p), warn{end+1} = sprintf('unknown property ''%s'' ignored',g(iP)); continue; end %#ok<AGROW>
    D(end+1) = struct('name',nm,'prop',p,'val',num(g(iV)),'sd',csvNum(g(iS),num),'n',csvNum(g(iN),num),'unit',g(iU),'src',g(iR)); %#ok<AGROW>
    if ~isempty(g(iC)), D(end).sd = num(g(iC))/100*D(end).val; end
end
end
