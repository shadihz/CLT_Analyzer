function wc = blSolve(m,ABD,As,cons,q)
% centre deflection of a square plate on mesh m under uniform pressure q
R = plateSolveQ(struct('mesh',m,'ABD',ABD,'As',As,'cons',cons,'press',[q 0 0 m.a m.b]));
[~,ic] = min(hypot(m.X(:,1) - m.a/2,m.X(:,2) - m.b/2)); wc = R.w(ic);
end
