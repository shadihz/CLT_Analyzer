function [r,nb] = matBasisRow(r,nm0,nm,st,TB)
% MATBASISROW  strengths of one imported table row as B-basis: the document's value (TB), else normal from mean, SD, n
% (old GUI basisStrengths). nb = number of strengths set.
% Module: gui (private)  |  used by: matImport
nb = 0; sch = materialSchema();
for p = {'Xt','Xc','Yt','Yc','S'}
    c = find(strcmp({sch.prop},p{1})) + 1; bv = NaN;
    if ~isempty(TB), bv = TB.B(strcmp(TB.material,nm0) & strcmp(TB.property,p{1})); end
    i = find(strcmp(st.material,nm) & strcmp(st.property,p{1}),1);
    if (isempty(bv) || isnan(bv)) && ~isempty(i), bv = basisFromStats(st.mean(i),st.sd(i),st.n(i)); end
    if ~isempty(bv) && isfinite(bv), r{c} = bv; nb = nb + 1; end
end
end
