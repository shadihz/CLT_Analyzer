function f = stackFit(p,P,loads,F,plate,opt)
% Module: study (private)  |  used by: stackSearch
% objective of stackSearch for ply-index rows P (roadmap X34): failure R, buckling lambda or the smaller, over opt.sf; -Inf for
% an unbalanced stack when opt.balanced
pl = plate; if strcmp(opt.objective,'failure'), pl = []; end
[R,lam] = stackEval(p,P,loads,F,pl,opt.mn); v = [R lam min(R,lam)]/opt.sf;
f = v(:,strcmp(opt.objective,{'failure','buckling','both'}));
if opt.single && opt.balanced
    a = p.ang(P); u = setdiff(unique(abs(a(:)))',[0 90]); ok = true(size(f));
    for th = u, ok = ok & sum(a == th,2) == sum(a == -th,2); end
    f(~ok) = -Inf;
end
end
