function R = ncampNu12(L,mat,rid)
% Module: materials (private)  |  used by: parseNcamp
% nu12 means of the NCAMP lamina property summary: the value under each environment's Mean column
R = pdfRecord();
i0 = find(contains(L,'LAMINA MECHANICAL PROPERTY B-BASIS SUMMARY'),1); if isempty(i0), return; end
ie = find(~cellfun(@isempty,regexp(L(i0+1:min(end,i0+8)),'^\s*[A-Z]{3}(\s+[A-Z]{3})+\s*$','once')),1); if isempty(ie), return; end
ev = regexp(L{i0+ie},'[A-Z]{3}','match');
for k = i0+ie+1:min(numel(L),i0+ie+6)
    [~,a,b] = regexp(L{k},'Mean','match','start','end'); if numel(a) ~= numel(ev), continue; end
    r = find(~cellfun(@isempty,regexp(L(k+1:min(numel(L),k+40)),['^\s*' char(957) '\s*12\s{2,}'],'once')),1);
    if isempty(r), return; end
    [v,cv] = numbersAt(L{k+r}); cm = (a + b)/2;
    for i = 1:numel(v)
        [dm,j] = min(abs(cm - cv(i))); if dm < 10, R(end+1) = pdfRecord(mat,ev{j},'nu12','',v(i),NaN,NaN,NaN,[rid ' lamina property summary'],1); end %#ok<AGROW>
    end
    return
end
end
