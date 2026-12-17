function [info,bs,Uf,lam,prev] = nlBranch(c,info,bs,step,Uf,lam,Ut,lt)
% Module: plate (private)  |  used by: nlArcPath, nlLoadPath
% after a converged step from (Uf, lam) to (Ut, lt) (roadmap X102): without the bifurcation option the new state and the increment
% prev; otherwise the inertia of K is compared with the previous step, a change is located and classified (nlCritical) and recorded,
% and with 'switch' a bifurcation starts the other branch (nlSwitch). step(s) = the step of fraction s from (Uf, lam). Warnings of the
% nearly singular solves near the point do not reach the singular checks (lastwarn is restored, X44)
prev = Ut - Uf;
if bs.mode
    lw = lastwarn; n = nlInertia(c,Ut,lt);
    if n ~= bs.neg, [info,bs,Ut,lt,prev,n] = nlCritical(c,info,bs,step,Uf,lam,Ut,lt,prev,n); end
    bs.neg = n; lastwarn(lw);
end
Uf = Ut; lam = lt;
end
