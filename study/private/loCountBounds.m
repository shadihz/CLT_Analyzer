function [ub,lfC,siC,keep] = loCountBounds(cnt,ev,st,C,w,lamUB)
% Module: study (private)  |  used by: layupOptimise
% per stack count (rows of cnt): failure factor lfC and stiffness index siC (they depend only on the counts for in-plane loads),
% upper bound ub = [score buckling] from the rearrangement bound (lamUB: the buckling bound from the rearranged rows of C, see
% layupOptimise); keep = false where min10 / maxShare rule it out
opt = ev.opt; nC = size(st,1); nr = size(cnt,1);
ub = zeros(nr,2); lfC = zeros(nr,1); siC = lfC; keep = true(nr,1);
for r = 1:nr
    hh = cell2mat(arrayfun(@(c) repmat(st(c,:),1,cnt(r,c)),1:nC,'UniformOutput',false)); full = [hh fliplr(hh)];
    fr = arrayfun(@(g) nnz(full == g),ev.angs)/numel(full);
    if (opt.min10 && any(fr < 0.1 - 1e-12)) || (opt.maxShare > 0 && any(fr > opt.maxShare + 1e-12)), keep(r) = false; continue; end
    lfC(r) = loFpf(ev,full,ev.t); siC(r) = loStiffIndex(ev,full); ubB = lamUB(loRearr(C,cnt(r,:),w)); ub(r,:) = [loScore(opt.objective,ubB,lfC(r),siC(r)) ubB];
end
end
