function g = nmLoad(F,f,dt,N,o,ray)
% Module: plate (private)  |  used by: plateNewmark
% external load of time step s = 0..N: F f(s dt); with o.pc (prescribed support motion U0 f(t), roadmap X99: pc.m = M_fc U0,
% pc.k = K_fc U0 on the free DOF) minus the inertia and Rayleigh damping coupling pc.m a_s + (ray(1) pc.m + ray(2) pc.k) v_s, where
% a_s, v_s are the Newmark (average acceleration) acceleration and velocity of f from rest: what Newmark gives when the prescribed
% DOF are integrated with the rest (any history, jumps included). Without o.pc the load is F f(s dt), as before X99
if ~isfield(o,'pc') || isempty(o.pc), g = @(s) F*f(s*dt); return; end
fs = f((0:N)*dt); as = zeros(1,N + 1); vs = as;
for s = 1:N, as(s + 1) = 4/dt^2*(fs(s + 1) - fs(s)) - 4/dt*vs(s) - as(s); vs(s + 1) = vs(s) + dt/2*(as(s) + as(s + 1)); end
c = ray(1)*o.pc.m + ray(2)*o.pc.k;
g = @(s) F*fs(s + 1) - o.pc.m*as(s + 1) - c*vs(s + 1);
end
