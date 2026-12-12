function opt = nlDefaults(opt)
% Module: plate (private)  |  used by: plateNLSolve
% defaults of the large-deflection solve options: steps 10, tol 1e-6, maxit 30, power 2; maxSteps (arc-length path, X91) 10 x steps
d = struct('steps',10,'tol',1e-6,'maxit',30,'power',2);
for f = fieldnames(d)'
    if ~isfield(opt,f{1}) || isempty(opt.(f{1})), opt.(f{1}) = d.(f{1}); end
end
if ~isfield(opt,'maxSteps') || isempty(opt.maxSteps), opt.maxSteps = 10*opt.steps; end
end
