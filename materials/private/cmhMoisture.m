function cls = cmhMoisture(B,it,ec)
% Module: materials (private)  |  used by: cmhColumns
% condition of each column: A (Ambient / Dry), W (a moisture content, or conditioned at T, %RH on the Equilibrium line), ? otherwise
cls = repmat({'?'},1,numel(ec));
if it < numel(B) && startsWith(strtrim(B{it+1}),'Moisture')
    [tok,j] = cmhLineTokens(B{it+1},')','\S+',ec);
    cls(j(strcmpi(tok,'ambient') | strcmpi(tok,'dry'))) = {'A'};
    cls(j(~isnan(str2double(tok)))) = {'W'};
end
if it + 2 <= numel(B) && startsWith(strtrim(B{it+2}),'Equilibrium')
    [tok,j] = cmhLineTokens(B{it+2},'RH','\S+( \S+)*',ec);
    w = j(contains(tok,'%')); cls(w(strcmp(cls(w),'?'))) = {'W'};
end
end
