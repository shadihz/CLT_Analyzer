function [v,st,warn] = csvValues(Dm,name,sch)
% Module: materials (private)  |  used by: csvMaterial
% values of one material's records in table units (NaN = not given; the last of a repeated property wins), statistics rows and
% warnings (repeated property, CoV above 20 %); a record without a source takes the material's first source
P = {sch.prop}; v = NaN(1,numel(P)); st = cell(0,6); warn = {};
k1 = find(~cellfun(@isempty,{Dm.src}),1); srcM = ''; if ~isempty(k1), srcM = Dm(k1).src; end
for q = 1:numel(Dm)
    j = find(strcmp(P,Dm(q).prop)); [fa,off] = unitFactor(sch(j).cls,Dm(q).unit);
    if ~isfinite(Dm(q).val), error('importMaterialCSV:value','%s: %s is not a number.',name,Dm(q).prop); end
    if ~isnan(v(j)), warn{end+1} = sprintf('%s: %s given twice, the last value is used',name,P{j}); end %#ok<AGROW>
    v(j) = Dm(q).val*fa + off; sdv = Dm(q).sd*fa;
    if sdv < 0, error('importMaterialCSV:value','%s: the SD of %s is negative.',name,P{j}); end
    if sdv/abs(v(j)) > 0.2, warn{end+1} = sprintf('%s: CoV of %s is %.0f %% (above 20 %%)',name,P{j},100*sdv/abs(v(j))); end %#ok<AGROW>
    src = Dm(q).src; if isempty(src), src = srcM; end
    st(end+1,:) = {name,P{j},v(j),sdv,Dm(q).n,src}; %#ok<AGROW>
end
end
