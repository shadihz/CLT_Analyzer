function [Uf,tr] = quadTransient(PQ,m,Kf,Fp,free,T,U0p,KU0p,varargin)
% Module: plate (private)  |  used by: quadSolve
% linear transient response on a general mesh (roadmap X59), as plateTransient on the grid: Newmark on the free DOF (edge frames),
% w history at the free node nearest to the probe (default: the centre of the bounding box); tr.ftp = load factor at the peak,
% tr.Uhist = saved states (all DOF, global axes) for plateAtStep. varargin = nl: large deflection (roadmap X60, plateNewmark); U0p prescribed displacement (X96, edge frames) in the saved states;
% its mass and damping coupling (KU0p = Kp U0p) enters the free DOF (X99, nmLoad)
M = T'*quadMass(PQ,m)*T; Mf = M(free,free); Mf = (Mf + Mf')/2;
pr = [m.a m.b]/2; if isfield(PQ.trans,'probe') && ~isempty(PQ.trans.probe), pr = PQ.trans.probe; end
iw = find(mod(free,5) == 3); [~,k] = min(sum((m.X((free(iw) + 2)/5,:) - pr).^2,2)); ip = iw(k);   % a held node has no history
U0 = zeros(numel(free),1); if isfield(PQ.trans,'U0') && ~isempty(PQ.trans.U0), U0 = T'*PQ.trans.U0(:); U0 = U0(free); end
o = PQ.trans; Fv = Fp(free); if isfield(o,'Fw'), o.Fw = o.Fw(free); Fv = Fv - o.Fw; end   % the weight: a dead load (X105)
if any(U0p), o.pc = struct('m',M(free,:)*U0p,'k',KU0p(free)); end
[tr,Uf,tr.ftp] = plateNewmark(Kf,Mf,Fv,U0,ip,o,varargin{:});
Uh = zeros(size(T,1),size(tr.Us,2)); Uh(free,:) = tr.Us; Uh = Uh + U0p*tr.f(round(tr.ts/tr.dt) + 1); tr.Uhist = num2cell(T*Uh,1); tr = rmfield(tr,'Us');
end
