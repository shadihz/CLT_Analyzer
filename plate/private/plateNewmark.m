function [tr,Up,fp] = plateNewmark(K,M,F,U0,ip,o,nl)
% Module: plate (private)  |  used by: plateTransient, quadTransient
% linear transient response M a + C v + K u = F f(t), Newmark average acceleration (beta = 1/4, gamma = 1/2): stable for any step,
% no numerical damping (roadmap E7). K, M, F on the free DOFs; U0 initial displacement (at rest); ip = probe w among the free DOFs.
% o (P.trans): hist 'none' | 'step' | 'pulse' | 'ramp' | 'halfsine' | 'sine' | 'triangle' | 'table' (o.table = [t f]); td duration
% (pulse, ramp, half-sine, triangle) or period (sine) [s]; T end time (0 = td + 3 T1); dt (0 = T1/40); zeta Rayleigh damping ratio,
% matched at the first two frequencies; nsave states kept for playback (default 200).
% tr: t, wp (probe w), E (kinetic + strain energy), f (load factor), ts and Us (saved states), T1, dt, wst (static w of the full
% load), tpeak, wpeak; Up = state at the largest |w| of the probe, fp = load factor then.
% Steps (plate/private): loadHistory, newmarkSteps, rayleighC, nmLoad (o.pc: mass and damping coupling of a prescribed support
% motion, roadmap X99), then the time steps. nl (optional, roadmap X60): large deflection,
% nl.f(u,ft) = [fint, KT] on the free DOF at load factor ft (nlFree), nl.tol, nl.maxit; each step iterates (nmNewton); tr.E = kinetic energy + work of the
% internal forces since the start, tr.Ek = kinetic energy (K stays the linear stiffness for the frequencies and the damping).
% o.Fw (roadmap X105): the weight, a dead load on the free DOF: the run starts in static equilibrium under it (U0 + K\Fw) and it acts
% at every step besides F f(t).
sh = 1; [~,d] = eigPairs(K + sh*M,M,10,'smallest'); w = sqrt(max(d - sh,0)); w = w(w > max(2*pi*0.01,1e-4*max(w)));   % skip rigid modes (as the modal path: above 0.01 Hz), e.g. in-plane motion without supports
w = w(1:min(2,end)); w1 = w(1); T1 = 2*pi/w1;
td = 0; if isfield(o,'td'), td = o.td; end
f = loadHistory(o,td);
[~,dt,N] = newmarkSteps(o,td,T1);
[C,ray,z] = rayleighC(o,w,M,K); gv = nmLoad(F,f,dt,N,o,ray);
[u,Fd] = nmDead(o,U0,K + 1e-8*w1^2*M); g = @(s) gv(s) + Fd;
 v = zeros(size(u)); isNL = nargin > 6; fo = K*u; if isNL, fo = nl.f(u,f(0)); end; a = M\(g(0) - fo); W = 0;
dK = decomposition(K + 4/dt^2*M + 2/dt*C);                % factorised once
ns = 200; if isfield(o,'nsave'), ns = o.nsave; end; js = unique(round(linspace(0,N,min(ns,N + 1))));
tr.t = (0:N)*dt; tr.wp = zeros(1,N + 1); tr.E = tr.wp; tr.Ek = tr.wp; tr.wp(1) = u(ip); tr.E(1) = ~isNL*(u'*K*u)/2;
Us = zeros(numel(u),numel(js)); Us(:,1) = u; best = abs(u(ip)); Up = u; fp = f(0);
for s = 1:N
    tn = s*dt;
    if isNL, [un,fn] = nmNewton(nl,u,v,a,g(s),M,C,dt,f(tn)); W = W + (fo + fn)'*(un - u)/2; fo = fn;   % work of the internal forces (trapezoid)
    else, un = dK\(g(s) + M*(4/dt^2*u + 4/dt*v + a) + C*(2/dt*u + v)); end
    an = 4/dt^2*(un - u) - 4/dt*v - a; v = v + dt/2*(a + an); u = un; a = an;
    tr.wp(s + 1) = u(ip); tr.Ek(s + 1) = v'*M*v/2; tr.E(s + 1) = tr.Ek(s + 1) + W + ~isNL*(u'*K*u)/2;
    q = find(js == s); if ~isempty(q), Us(:,q) = u; end
    if abs(u(ip)) > best, best = abs(u(ip)); Up = u; fp = f(tn); end
end
ws = (K + 1e-8*w1^2*M)\F; tr.ts = js*dt; tr.Us = Us; tr.T1 = T1; tr.dt = dt; tr.f = f(tr.t); tr.wst = ws(ip); tr.hist = o.hist; tr.zeta = z; tr.ray = ray; tr.w12 = w(:)';   % static reference with a tiny shift: rigid in-plane modes carry no transverse load
[~,ik] = max(abs(tr.wp)); tr.tpeak = tr.t(ik); tr.wpeak = tr.wp(ik);
end
