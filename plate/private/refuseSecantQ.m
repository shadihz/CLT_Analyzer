function refuseSecantQ(PQ)
% Module: plate (private)  |  used by: plateSolveQ, plateEigQ
% nonlinear in-plane shear (roadmap E9) on the general meshes works with the static analysis only (with or without large deflection,
% X44); transient, modal and buckling inputs that carry PQ.sec are refused (the wrappers send modal / buckling without it: initial stiffness)
if isfield(PQ,'sec') && ~isempty(PQ.sec) && isfield(PQ,'analysis') && ~strcmp(PQ.analysis,'static')
    error('plateSolveQ:secant','Nonlinear in-plane shear (option 7) on the general meshes works with the static analysis only (with or without large deflection): switch the transient analysis or option 7 off.');
end
end
