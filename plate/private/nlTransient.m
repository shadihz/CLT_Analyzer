function nl = nlTransient(opt,f)
% Module: plate (private)  |  used by: plateStaticSolve, quadSolve
% options of the large-deflection transient (roadmap X60): f(u) = [fint, KT] on the free DOF; tolerance and iterations from P.nlin
% (opt.tol default 1e-8, opt.maxit default 30)
nl = struct('f',f,'tol',1e-8,'maxit',30);
if isfield(opt,'tol') && ~isempty(opt.tol), nl.tol = opt.tol; end
if isfield(opt,'maxit') && ~isempty(opt.maxit), nl.maxit = opt.maxit; end
end
