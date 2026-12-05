function rvT = studyRv(D)
% STUDYRV  the random inputs (or design factors) of the table rows D {kind, target, distribution, CoV [%]}: target as for the sweep
% (material row and property, load component, ply numbers); mean = the current value (old GUI rvFromTable).
% Module: gui (private)  |  used by: studyDoe
rvT = struct('kind',{},'mat',{},'prop',{},'comp',{},'plies',{},'dist',{},'cov',{});
for k = 1:size(D,1)
    tk = strsplit(strtrim(D{k,2})); n = str2double(tk); r = struct('kind','','mat',[],'prop','','comp',[],'plies',[],'dist',D{k,3},'cov',D{k,4}/100);
    switch D{k,1}
        case 'Material property', r.kind = 'mat'; r.mat = n(1); r.prop = tk{end};
        case 'Load component',    r.kind = 'load'; r.comp = n(1);
        case 'Ply thickness',     r.kind = 'thick'; r.plies = n;
        otherwise,                r.kind = 'angle'; r.plies = n;
    end
    rvT(end+1) = r; %#ok<AGROW>
end
end
