function [bs,info] = nlBranchInit(opt,arc,info)
% Module: plate (private)  |  used by: nlArcPath, nlLoadPath
% state of the bifurcation check of the large-deflection solve (roadmap X102): opt.branch 'off' (default, nothing changes), 'detect'
% (critical points in info.crit, the eigenvector of the first bifurcation in info.phi; a warning under load control) or 'switch'
% (arc-length path only: leaves the branch at each bifurcation, info.switched); opt.branchSign = -1 injects the eigenvector the other
% way. bs.mode 0 / 1 / 2, bs.neg = negative pivots of the last step, bs.sw = switched at least once
m = 'off'; if isfield(opt,'branch') && ~isempty(opt.branch), m = opt.branch; end
bs = struct('mode',find(strcmp(m,{'off','detect','switch'})) - 1,'arc',arc,'neg',0,'sw',false,'sign',1);
if isempty(bs.mode), error('plateSolve:branch','The bifurcation option P.nlin.branch must be ''off'', ''detect'' or ''switch''.'); end
if bs.mode == 2 && ~arc, error('plateSolve:branchLoad','Branch switching needs the arc-length path (P.nlin.path = ''arc''); under load control a bifurcation can only be detected (branch ''detect'').'); end
if isfield(opt,'branchSign') && isequal(opt.branchSign,-1), bs.sign = -1; end
if bs.mode, info.crit = zeros(0,5); info.phi = []; info.switched = zeros(0,2); end
end
