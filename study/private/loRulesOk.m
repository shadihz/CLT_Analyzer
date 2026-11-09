function ok = loRulesOk(h,opt,angs)
% Module: study (private)  |  used by: loEvaluate
% full-sequence check of the stacking rules for the half layup h (independent of the search's incremental checks)
fu = [h fliplr(h)]; np = numel(fu); fr2 = arrayfun(@(g) nnz(fu == g),angs)/np; okR = true(1,5);
if opt.contig > 0, okR(1) = max(diff(find([true diff(fu) ~= 0 true]))) <= opt.contig; end   % longest run of one angle
if opt.outer45, okR(2) = numel(h) >= 2 && abs(h(1)) == 45 && h(2) == -h(1); end
if opt.no090, okR(3) = ~any((fu(1:end-1) == 0 & fu(2:end) == 90) | (fu(1:end-1) == 90 & fu(2:end) == 0)); end
if opt.min10, okR(4) = all(fr2 >= 0.1 - 1e-12); end
if opt.maxShare > 0, okR(5) = all(fr2 <= opt.maxShare + 1e-12); end
ok = all(okR);
end
