function d = plateConvTable(cv)
% PLATECONVTABLE  rows of the convergence table: quantity, the three values, observed order, extrapolated value, estimated error of
% the finest mesh [%], verdict (the numbers of plateConvText).
% Module: gui (private)  |  used by: plateResultsView
nq = size(cv.val,1); d = cell(nq,8);
for k = 1:nq
    e = cv.est(k); p = NaN; f = NaN; er = NaN; if e.ok, p = e.p; f = e.fext; er = 100*e.err; end
    d(k,:) = {cv.name{k},cv.val(k,1),cv.val(k,2),cv.val(k,3),p,f,er,ternary(cv.pass(k),'converged','NOT converged')};
end
end
