function r = modelStudy(m,o)
% MODELSTUDY  the study of m.study on the analysed model (pure; plan W2b S5, old GUI runStudy / studyDispatch): r.kind, r.T (table for
% Export CSV), r.data and r.colN (the shown table), r.msg (status line), r.plot (what the drawing needs). Errors carry the reason.
%   o.progress (optional): function of the done fraction of a Monte Carlo run, returns true to stop (a progress dialog).
% Module: gui (public)  |  used by: studyRun, validation
if nargin < 2, o = struct(); end
s = m.study; L = studyLists(); basis = startsWith(s.kind,'Basis values');
if ~basis && isempty(m.res.R), error('run the laminate analysis first (step 1).'); end
opt = struct(); if ~basis, opt.ro = shearLaws(m,m.res.M); end
oName = L.outs{1}{strcmp(L.outs{2},s.out)}; fn = [L.fns{:}];
r = feval(fn{strcmp([L.kinds{:}],s.kind)},m,opt,oName,o);              % studySweep, studySens, studyDoe, studyMC, ... (L.fns)
r.kind = s.kind;
end
