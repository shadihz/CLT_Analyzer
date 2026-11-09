function [Mi,state,ev] = pfDiscount(Mi,Mp,R,SR,state,ev,lam,hit,opt,big)
% Module: failure (private)  |  used by: progressiveFailure
% the plies hit at load factor lam crack (E2, G12 x dm; only the fibre strength is checked afterwards) or, where the fibre term
% governs (largest stress / strength ratio), break (E1, E2, G12 x df); events rows [factor ply state NaN]
for k = hit'
    r = 2*k - 1:2*k; [~,j] = min(SR(r)); sg = lam*R.sigMm(r(j),:) + R.sigMh(r(j),:);
    new = 2;
    if sg(1) >= 0, X = R.Me.Xt(k); else, X = R.Me.Xc(k); end
    if sg(2) >= 0, Y = R.Me.Yt(k); else, Y = R.Me.Yc(k); end
    if state(k) == 0 && abs(sg(1))/X < max(abs(sg(2))/Y,abs(sg(3))/R.Me.S(k)), new = 1; end
    state(k) = new; ev(end+1,:) = [lam k new NaN]; %#ok<AGROW>
    Mi.Yt(k) = big; Mi.Yc(k) = big; Mi.S(k) = big; Mi.E2(k) = Mp.E2(k)*opt.dm; Mi.G12(k) = Mp.G12(k)*opt.dm;
    if new == 2, Mi.E1(k) = Mp.E1(k)*opt.df; Mi.E2(k) = Mp.E2(k)*opt.df; Mi.G12(k) = Mp.G12(k)*opt.df; Mi.Xt(k) = big; Mi.Xc(k) = big; end
end
end
