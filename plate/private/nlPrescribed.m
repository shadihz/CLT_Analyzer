function [U0,fr] = nlPrescribed(opt,nd,free,fint)
% Module: plate (private)  |  used by: plateNLSolve
% prescribed displacement opt.U0 of the large-deflection solve (roadmap X96; zeros without it) and its residual scale fr = |fint(U0)|
% on the free DOF (a pure displacement load has no external force to measure the residual against)
U0 = zeros(nd,1); fr = 0;
if ~isfield(opt,'U0') || ~any(opt.U0), return; end
U0 = opt.U0; f0 = fint(U0); fr = norm(f0(free));
end
