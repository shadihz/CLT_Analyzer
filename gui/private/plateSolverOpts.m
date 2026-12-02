function an = plateSolverOpts(p,R,L)
% PLATESOLVEROPTS  stabilisation, large deflection, plate theory of the plate inputs (old GUI readAnalysis).
% Module: gui (private)  |  used by: modelPlateInput
n = p.nlin; an.stab = p.stab;
an.nlin = struct('on',logical(n.on),'steps',round(n.steps),'tol',1e-6,'maxit',30,'imp',n.imp*n.on,'green',logical(n.green));
an.theory = p.theory;                                   % the solvers refuse RZT where it is not available
if strcmp(an.theory,'rzt'), an.rzt = rztStiffness(R,L); end
end
