function nlWarnPassed(info)
% Module: plate (private)  |  used by: nlLoadPath
% one warning at the end of load control when it passed a bifurcation (roadmap X102): the states beyond it lie on an unstable branch
% (issued at the end: a bisected step clears lastwarn)
if ~isfield(info,'crit') || ~any(info.crit(:,3) == 2), return; end
l = info.crit(find(info.crit(:,3) == 2,1),1);
warning('plateSolve:passedBifurcation',['The large-deflection solve passed a bifurcation (buckling) at load factor %.4g: beyond it the ' ...
    'results lie on an unstable branch. An initial imperfection, or the arc-length path with branch switching, follows the buckled branch.'],l);
end
