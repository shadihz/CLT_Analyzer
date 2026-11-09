function [tr,Up,fp] = plateNewmark(K,M,F,U0,ip,o)
% Module: plate (private)  |  used by: plateSolve
% linear transient response M a + C v + K u = F f(t), Newmark average acceleration (beta = 1/4, gamma = 1/2): stable for any step,
% no numerical damping (roadmap E7). K, M, F on the free DOFs; U0 initial displacement (at rest); ip = probe w among the free DOFs.
% o (P.trans): hist 'none' | 'step' | 'pulse' | 'ramp' | 'halfsine' | 'sine' | 'triangle' | 'table' (o.table = [t f]); td duration
% (pulse, ramp, half-sine, triangle) or period (sine) [s]; T end time (0 = td + 3 T1); dt (0 = T1/40); zeta Rayleigh damping ratio,
% matched at the first two frequencies; nsave states kept for playback (default 200).
% tr: t, wp (probe w), E (kinetic + strain energy), f (load factor), ts and Us (saved states), T1, dt, wst (static w of the full
% load), tpeak, wpeak; Up = state at the largest |w| of the probe, fp = load factor then.
sh = 1; [~,d] = eigPairs(K + sh*M,M,10,'smallest'); w = sqrt(max(d - sh,0)); w = w(w > max(2*pi*0.01,1e-4*max(w)));   % skip rigid modes (as the modal path: above 0.01 Hz), e.g. in-plane motion without supports
w = w(1:min(2,end)); w1 = w(1); T1 = 2*pi/w1;
td = 0; if isfield(o,'td'), td = o.td; end
switch o.hist
    case 'none',     f = @(t) 0*t;
    case 'step',     f = @(t) ones(size(t));
    case 'pulse',    f = @(t) double(t <= td);
    case 'ramp',     f = @(t) min(t/td,1);
    case 'halfsine', f = @(t) sin(pi*t/td).*(t <= td);
    case 'sine',     f = @(t) sin(2*pi*t/td);
    case 'triangle', f = @(t) max(1 - t/td,0);
    case 'table',    f = @(t) interp1(o.table(:,1),o.table(:,2),t,'linear',0);
    otherwise, error('plateSolve:transient','Unknown load history ''%s''.',o.hist);
end
T = 0; if isfield(o,'T'), T = o.T; end; if ~(T > 0), T = td + 3*T1; end
dt = 0; if isfield(o,'dt'), dt = o.dt; end; if ~(dt > 0), dt = T1/40; end
N = max(1,ceil(T/dt - 1e-9)); dt = T/N;
z = 0; if isfield(o,'zeta'), z = o.zeta; end; C = sparse(size(K,1),size(K,2)); ray = [0 0];
if z > 0
    w2 = w(end); if w2 > w1*(1 + 1e-6), ray = [2*z*w1*w2/(w1 + w2), 2*z/(w1 + w2)]; else, ray = [0, 2*z/w1]; end
    C = ray(1)*M + ray(2)*K;
end
u = U0; v = zeros(size(u)); a = M\(F*f(0) - K*u);
dK = decomposition(K + 4/dt^2*M + 2/dt*C);                % factorised once
ns = 200; if isfield(o,'nsave'), ns = o.nsave; end; js = unique(round(linspace(0,N,min(ns,N + 1))));
tr.t = (0:N)*dt; tr.wp = zeros(1,N + 1); tr.E = tr.wp; tr.wp(1) = u(ip); tr.E(1) = (v'*M*v + u'*K*u)/2;
Us = zeros(numel(u),numel(js)); Us(:,1) = u; best = abs(u(ip)); Up = u; fp = f(0);
for s = 1:N
    tn = s*dt; un = dK\(F*f(tn) + M*(4/dt^2*u + 4/dt*v + a) + C*(2/dt*u + v));
    an = 4/dt^2*(un - u) - 4/dt*v - a; v = v + dt/2*(a + an); u = un; a = an;
    tr.wp(s + 1) = u(ip); tr.E(s + 1) = (v'*M*v + u'*K*u)/2;
    q = find(js == s); if ~isempty(q), Us(:,q) = u; end
    if abs(u(ip)) > best, best = abs(u(ip)); Up = u; fp = f(tn); end
end
ws = (K + 1e-8*w1^2*M)\F; tr.ts = js*dt; tr.Us = Us; tr.T1 = T1; tr.dt = dt; tr.f = f(tr.t); tr.wst = ws(ip); tr.hist = o.hist; tr.zeta = z; tr.ray = ray; tr.w12 = w(:)';   % static reference with a tiny shift: rigid in-plane modes carry no transverse load
[~,ik] = max(abs(tr.wp)); tr.tpeak = tr.t(ik); tr.wpeak = tr.wp(ik);
end
