function [T,dt,N] = newmarkSteps(o,td,T1)
% Module: plate (private)  |  used by: plateNewmark
% end time T (0 = td + 3 T1) and N equal steps dt (0 = T1/40) of the transient run
T = 0; if isfield(o,'T'), T = o.T; end; if ~(T > 0), T = td + 3*T1; end
dt = 0; if isfield(o,'dt'), dt = o.dt; end; if ~(dt > 0), dt = T1/40; end
N = max(1,ceil(T/dt - 1e-9)); dt = T/N;
end
